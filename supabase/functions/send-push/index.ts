// Supabase Edge Function: send-push
//
// Sends FCM HTTP v1 notifications to every token stored in
// public.device_tokens. The private key never leaves the Edge Function.
//
// Required secrets (Dashboard → Project Settings → Edge Functions → Secrets):
//   SUPABASE_URL                 (provided automatically, but set if missing)
//   SUPABASE_SERVICE_ROLE_KEY    (provided automatically)
//   SUPABASE_ANON_KEY
//   FCM_SERVICE_ACCOUNT_JSON     (full Firebase service-account JSON, as one line)
// Optional:
//   CRON_SECRET                  (allows scheduled calls without a user JWT)

type ServiceAccount = {
  client_email: string;
  private_key: string;
  project_id: string;
};

type PushBody = {
  title: string;
  body: string;
  data?: Record<string, unknown>;
  tokens?: string[];
};

const cors = {
  'Access-Control-Allow-Origin': '*',
  'Access-Control-Allow-Headers':
    'authorization, x-client-info, apikey, content-type, x-cron-secret',
  'Access-Control-Allow-Methods': 'POST, OPTIONS',
};

Deno.serve(async (req: Request) => {
  if (req.method === 'OPTIONS') {
    return new Response('ok', { headers: cors });
  }
  if (req.method !== 'POST') {
    return json({ ok: false, error: 'Method not allowed' }, 405);
  }

  try {
    const supabaseUrl = required('SUPABASE_URL');
    const serviceKey = required('SUPABASE_SERVICE_ROLE_KEY');
    const anonKey = Deno.env.get('SUPABASE_ANON_KEY') || serviceKey;

    if (!(await isAuthorized(req, supabaseUrl, anonKey))) {
      return json({ ok: false, error: 'Unauthorized' }, 401);
    }

    const body = (await req.json()) as PushBody;
    if (!body?.title || !body?.body) {
      return json({ ok: false, error: 'title and body are required' }, 400);
    }

    const tokens = Array.isArray(body.tokens) && body.tokens.length
      ? body.tokens.filter((t) => typeof t === 'string' && t.length > 0)
      : await storedTokens(supabaseUrl, serviceKey);

    if (!tokens.length) {
      return json({ ok: true, sent: 0, failed: 0, skipped: 'no tokens' });
    }

    const account = JSON.parse(
      required('FCM_SERVICE_ACCOUNT_JSON'),
    ) as ServiceAccount;
    const accessToken = await googleAccessToken(account);
    const projectId = account.project_id;
    const endpoint =
      `https://fcm.googleapis.com/v1/projects/${projectId}/messages:send`;

    const data: Record<string, string> = {};
    for (const [key, value] of Object.entries(body.data ?? {})) {
      data[key] = String(value);
    }

    let sent = 0;
    let failed = 0;
    const errors: string[] = [];

    for (const token of tokens) {
      const response = await fetch(endpoint, {
        method: 'POST',
        headers: {
          Authorization: `Bearer ${accessToken}`,
          'Content-Type': 'application/json',
        },
        body: JSON.stringify({
          message: {
            token,
            notification: { title: body.title, body: body.body },
            data,
            android: {
              notification: {
                channelId: 'fit_boubaker_push',
                priority: 'HIGH',
              },
            },
          },
        }),
      });

      if (response.ok) {
        sent++;
      } else {
        failed++;
        const detail = await response.text();
        if (errors.length < 5) errors.push(detail.slice(0, 300));
        // Unregistered tokens are stale — remove them from the database.
        if (detail.includes('UNREGISTERED')) {
          await fetch(
            `${supabaseUrl}/rest/v1/device_tokens?token=eq.${encodeURIComponent(token)}`,
            {
              method: 'DELETE',
              headers: restHeaders(serviceKey),
            },
          );
        }
      }
    }

    return json({ ok: failed === 0, sent, failed, errors });
  } catch (error) {
    return json({ ok: false, error: String(error) }, 500);
  }
});

function json(value: unknown, status = 200): Response {
  return new Response(JSON.stringify(value), {
    status,
    headers: { ...cors, 'Content-Type': 'application/json' },
  });
}

function required(name: string): string {
  const value = Deno.env.get(name);
  if (!value) throw new Error(`Missing secret: ${name}`);
  return value;
}

function restHeaders(key: string): Record<string, string> {
  return {
    apikey: key,
    Authorization: `Bearer ${key}`,
    'Content-Type': 'application/json',
  };
}

async function isAuthorized(
  req: Request,
  supabaseUrl: string,
  anonKey: string,
): Promise<boolean> {
  const cronSecret = Deno.env.get('CRON_SECRET');
  if (cronSecret && req.headers.get('x-cron-secret') === cronSecret) return true;

  const auth = req.headers.get('Authorization');
  if (!auth?.startsWith('Bearer ')) return false;
  const jwt = auth.substring(7).trim();
  if (!jwt) return false;

  const userResponse = await fetch(`${supabaseUrl}/auth/v1/user`, {
    headers: {
      apikey: anonKey,
      Authorization: `Bearer ${jwt}`,
    },
  });
  return userResponse.ok;
}

async function storedTokens(
  supabaseUrl: string,
  serviceKey: string,
): Promise<string[]> {
  const response = await fetch(
    `${supabaseUrl}/rest/v1/device_tokens?select=token`,
    { headers: restHeaders(serviceKey) },
  );
  if (!response.ok) throw new Error(`Token lookup failed: ${response.status}`);
  const rows = (await response.json()) as Array<{ token: string }>;
  return rows.map((r) => r.token).filter(Boolean);
}

async function googleAccessToken(account: ServiceAccount): Promise<string> {
  const jwt = await signJwt(account);
  const response = await fetch('https://oauth2.googleapis.com/token', {
    method: 'POST',
    headers: { 'Content-Type': 'application/x-www-form-urlencoded' },
    body: new URLSearchParams({
      grant_type: 'urn:ietf:params:oauth:grant-type:jwt-bearer',
      assertion: jwt,
    }),
  });
  if (!response.ok) {
    throw new Error(`Google OAuth failed: ${response.status} ${await response.text()}`);
  }
  const payload = (await response.json()) as { access_token: string };
  return payload.access_token;
}

async function signJwt(account: ServiceAccount): Promise<string> {
  const now = Math.floor(Date.now() / 1000);
  const header = b64url(JSON.stringify({ alg: 'RS256', typ: 'JWT' }));
  const claims = b64url(JSON.stringify({
    iss: account.client_email,
    scope: 'https://www.googleapis.com/auth/firebase.messaging',
    aud: 'https://oauth2.googleapis.com/token',
    iat: now,
    exp: now + 3600,
  }));
  const unsigned = `${header}.${claims}`;

  const pem = account.private_key.replace(/\\n/g, '\n');
  const key = await crypto.subtle.importKey(
    'pkcs8',
    pemToDer(pem),
    { name: 'RSASSA-PKCS1-v1_5', hash: 'SHA-256' },
    false,
    ['sign'],
  );
  const signature = await crypto.subtle.sign(
    'RSASSA-PKCS1-v1_5',
    key,
    new TextEncoder().encode(unsigned),
  );
  return `${unsigned}.${bytesToB64url(new Uint8Array(signature))}`;
}

function pemToDer(pem: string): Uint8Array {
  const base64 = pem
    .replace(/-----BEGIN [^-]+-----/g, '')
    .replace(/-----END [^-]+-----/g, '')
    .replace(/\s/g, '');
  const binary = atob(base64);
  return Uint8Array.from(binary, (c) => c.charCodeAt(0));
}

function b64url(value: string): string {
  return bytesToB64url(new TextEncoder().encode(value));
}

function bytesToB64url(bytes: Uint8Array): string {
  let binary = '';
  for (const byte of bytes) binary += String.fromCharCode(byte);
  return btoa(binary).replace(/\+/g, '-').replace(/\//g, '_').replace(/=+$/, '');
}
