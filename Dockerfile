# syntax=docker/dockerfile:1
FROM node:24-alpine
WORKDIR /app

COPY <<'JS' server.cjs
const http = require('node:http');
const dns = require('node:dns').promises;
const domain = '8b9b.falixsrv.me';

async function target() {
  if (process.env.WS_HOST && process.env.WS_PORT)
    return {
      name: process.env.WS_HOST,
      port: Number(process.env.WS_PORT)
    };

  const records = await dns.resolveSrv(
    '_minecraft._tcp.' + domain
  );

  const first = records.sort(
    (a,b) => a.priority - b.priority
  )[0];

  if (!first?.name || first.name === '.')
    throw Error('No Minecraft SRV target');

  return first;
}

const server = http.createServer((req,res) => {
  res.writeHead(200, {'Content-Type':'text/plain'});
  res.end('Proxy running. Game connection checked only on WebSocket upgrade.\n');
});

server.on('upgrade', async (req, client, head) => {
  let upstream, peer, done = false;

  function fail(reason) {
    if (done) return;
    done = true;
    console.error('Upgrade failed:', reason);
    upstream?.destroy();
    client.end('HTTP/1.1 502 Bad Gateway\r\nConnection: close\r\nContent-Length: 0\r\n\r\n');
  }

  client.on('error', () => client.destroy());

  client.on('close', () => {
    done = true;
    upstream?.destroy();
    peer?.destroy();
  });

  if (req.method !== 'GET' ||
      req.headers.upgrade?.toLowerCase() !== 'websocket' ||
      !req.url.startsWith('/') ||
      !req.headers['sec-websocket-key'])
    return client.destroy();

  try {
    const {name,port} = await target();
    if (done) return;

    console.log('Trying', name, port);

    const headers = {
      Connection:'Upgrade',
      Upgrade:'websocket'
    };

    for (const key of [
      'origin',
      'sec-websocket-key',
      'sec-websocket-version',
      'sec-websocket-protocol',
      'sec-websocket-extensions'
    ])
      if (req.headers[key])
        headers[key] = req.headers[key];

    upstream = http.request({
      hostname:name,
      port,
      path:req.url,
      headers,
      agent:false
    });

    const timer = setTimeout(
      () => fail('Handshake timed out'), 12000
    );

    upstream.on('close', () => clearTimeout(timer));
    upstream.on('error', e => fail(e.message));

    upstream.on('response', res => {
      res.destroy();
      fail('HTTP ' + res.statusCode);
    });

    upstream.on('upgrade', (res,sock,extra) => {
      clearTimeout(timer);

      if (done) return sock.destroy();

      if (res.statusCode !== 101 ||
          res.headers.upgrade?.toLowerCase() !== 'websocket' ||
          !res.headers['sec-websocket-accept']) {
        sock.destroy();
        return fail('Invalid upgrade response');
      }

      done = true;
      peer = sock;

      sock.on('error', e => {
        console.error(e.message);
        sock.destroy();
      });

      sock.on('close', () => client.destroy());

      console.log('Upstream HTTP 101', name, port);

      let reply = 'HTTP/1.1 101 Switching Protocols\r\nConnection: Upgrade\r\nUpgrade: websocket\r\n';

      for (const key of [
        'sec-websocket-accept',
        'sec-websocket-protocol',
        'sec-websocket-extensions'
      ])
        if (res.headers[key])
          reply += key + ': ' + res.headers[key] + '\r\n';

      client.write(reply + '\r\n');

      if (extra.length) client.write(extra);
      if (head.length) sock.write(head);

      client.pipe(sock).pipe(client);
    });

    upstream.end();

  } catch (e) {
    fail(e.message);
  }
});

server.listen(
  Number(process.env.PORT || 10000),
  '0.0.0.0',
  () => console.log('Listening', server.address().port)
);
JS

USER node
EXPOSE 10000
CMD ["node","server.cjs"]
