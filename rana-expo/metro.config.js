const http = require('node:http');
const { getDefaultConfig } = require('expo/metro-config');

const config = getDefaultConfig(__dirname);
const enhance = config.server.enhanceMiddleware;
const hostedApi = process.env.EXPO_PUBLIC_API_URL;
const local = hostedApi && new URL(hostedApi);
const localWeb = local && ['127.0.0.1', 'localhost'].includes(local.hostname) && local.protocol === 'http:';

if (localWeb) {
  config.server.enhanceMiddleware = (middleware, server) => {
    const next = enhance ? enhance(middleware, server) : middleware;
    return (request, response, done) => {
      const parsed = new URL(request.url || '/', 'http://localhost');
      const path = parsed.pathname;
      const sourceHost = (request.headers.host || '').split(':')[0];
      if (!['127.0.0.1', 'localhost'].includes(sourceHost) ||
          !['/api/v2/', '/public/uploads/', '/uploads/'].some(prefix => path.startsWith(prefix))) {
        return next(request, response, done);
      }
      if (request.headers.origin && request.headers.origin !== 'http://' + request.headers.host) {
        response.writeHead(403).end();
        return;
      }
      const headers = { ...request.headers, host: local.host };
      delete headers.connection;
      delete headers.origin;
      const upstream = http.request(local, {
        method: request.method, path: path + parsed.search, headers,
      }, result => {
        const output = { ...result.headers };
        if (output.location) {
          const location = new URL(output.location, local);
          if (location.origin === local.origin) output.location = location.pathname + location.search;
        }
        response.writeHead(result.statusCode || 502, output);
        result.pipe(response);
      });
      upstream.on('error', () => {
        if (response.headersSent) return response.destroy();
        response.writeHead(502, { 'Content-Type': 'application/json' });
        response.end(JSON.stringify({ message: 'network_error' }));
      });
      response.on('close', () => { if (!response.writableEnded) upstream.destroy(); });
      request.pipe(upstream);
    };
  };
}

module.exports = config;
