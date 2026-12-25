/**
 * Mock RESTful API Server (Zero Dependencies - Node.js Built-in HTTP)
 *
 * Kompatibel dengan schema JSONPlaceholder (/posts) sehingga aplikasi Flutter
 * bisa berpindah mulus antara JSONPlaceholder publik dan Mock Server lokal ini.
 *
 * Jalankan:
 *   node server.js
 *
 * Endpoints:
 *   GET    /health      -> Cek status server
 *   GET    /posts       -> Ambil semua catatan/post
 *   GET    /posts/:id   -> Ambil detail 1 post berdasarkan ID
 *   POST   /posts       -> Tambah post baru (simpan di memori)
 *   PUT    /posts/:id   -> Perbarui post berdasarkan ID
 *   DELETE /posts/:id   -> Hapus post berdasarkan ID
 */

const http = require('node:http');

const PORT = Number(process.env.PORT || 3000);
const HOST = process.env.HOST || '0.0.0.0';

let nextId = 6;
let posts = [
  {
    id: 1,
    userId: 1,
    title: 'Apa itu RESTful API?',
    body: 'Bayangkan RESTful API seperti pelayan restoran: aplikasi memesan data (Request), pelayan mengambil dari dapur (Server), lalu mengantarkan hasilnya (Response JSON).',
  },
  {
    id: 2,
    userId: 1,
    title: '4 HTTP Method Wajib Tahu',
    body: 'GET untuk membaca data, POST untuk menambah data baru, PUT untuk memperbarui data, dan DELETE untuk menghapus data.',
  },
  {
    id: 3,
    userId: 1,
    title: 'Kenapa Flutter Cocok dengan REST API?',
    body: 'Satu backend REST API berbasis JSON bisa langsung melayani aplikasi Flutter di Android, iOS, dan Web sekaligus dengan ukuran payload yang ringan.',
  },
  {
    id: 4,
    userId: 2,
    title: 'Format JSON di Dart/Flutter',
    body: 'Dart punya dart:convert (jsonDecode & jsonEncode) untuk mengubah JSON menjadi objek Model yang aman (type-safe).',
  },
  {
    id: 5,
    userId: 2,
    title: 'Keunggulan Mock API saat Belajar',
    body: 'Dengan Mock API, kita bisa fokus belajar integrasi HTTP di Flutter tanpa harus repot membuat database dan backend dari nol terlebih dahulu.',
  },
];

function sendJson(res, statusCode, data) {
  const payload = JSON.stringify(data, null, 2);
  res.writeHead(statusCode, {
    'Content-Type': 'application/json; charset=utf-8',
    'Access-Control-Allow-Origin': '*',
    'Access-Control-Allow-Methods': 'GET, POST, PUT, PATCH, DELETE, OPTIONS',
    'Access-Control-Allow-Headers': 'Content-Type, Authorization, Accept',
  });
  res.end(payload);
}

function readJsonBody(req) {
  return new Promise((resolve, reject) => {
    let raw = '';
    req.on('data', (chunk) => {
      raw += chunk;
      if (raw.length > 1e6) {
        reject(new Error('Payload terlalu besar'));
      }
    });
    req.on('end', () => {
      if (!raw.trim()) return resolve({});
      try {
        resolve(JSON.parse(raw));
      } catch {
        reject(new Error('Body bukan format JSON yang valid'));
      }
    });
    req.on('error', reject);
  });
}

const server = http.createServer(async (req, res) => {
  const start = Date.now();
  const url = new URL(req.url || '/', `http://${req.headers.host || 'localhost'}`);
  const method = req.method || 'GET';
  const path = url.pathname;

  // Handle CORS preflight (penting untuk Flutter Web!)
  if (method === 'OPTIONS') {
    res.writeHead(204, {
      'Access-Control-Allow-Origin': '*',
      'Access-Control-Allow-Methods': 'GET, POST, PUT, PATCH, DELETE, OPTIONS',
      'Access-Control-Allow-Headers': 'Content-Type, Authorization, Accept',
    });
    res.end();
    return;
  }

  const log = (status) => {
    const ms = Date.now() - start;
    console.log(`[${new Date().toISOString()}] ${method.padEnd(6)} ${path.padEnd(16)} -> ${status} (${ms}ms)`);
  };

  try {
    // Health check
    if (method === 'GET' && path === '/health') {
      log(200);
      return sendJson(res, 200, {
        status: 'ok',
        service: 'restful-api-mock-server',
        totalPosts: posts.length,
      });
    }

    // GET /posts
    if (method === 'GET' && path === '/posts') {
      const limitParam = url.searchParams.get('_limit');
      const result = limitParam ? posts.slice(0, Number(limitParam)) : posts;
      log(200);
      return sendJson(res, 200, result);
    }

    // POST /posts
    if (method === 'POST' && path === '/posts') {
      const body = await readJsonBody(req);
      if (!body.title || !body.body) {
        log(400);
        return sendJson(res, 400, {
          error: 'Field "title" dan "body" wajib diisi.',
        });
      }
      const created = {
        id: nextId++,
        userId: Number(body.userId || 1),
        title: String(body.title).trim(),
        body: String(body.body).trim(),
      };
      posts = [created, ...posts];
      log(201);
      return sendJson(res, 201, created);
    }

    // /posts/:id
    const match = path.match(/^\/posts\/(\d+)$/);
    if (match) {
      const id = Number(match[1]);
      const index = posts.findIndex((p) => p.id === id);

      if (method === 'GET') {
        if (index === -1) {
          log(404);
          return sendJson(res, 404, { error: `Post dengan id ${id} tidak ditemukan` });
        }
        log(200);
        return sendJson(res, 200, posts[index]);
      }

      if (method === 'PUT' || method === 'PATCH') {
        if (index === -1) {
          log(404);
          return sendJson(res, 404, { error: `Post dengan id ${id} tidak ditemukan` });
        }
        const body = await readJsonBody(req);
        const updated = {
          ...posts[index],
          title: body.title !== undefined ? String(body.title).trim() : posts[index].title,
          body: body.body !== undefined ? String(body.body).trim() : posts[index].body,
          userId: body.userId !== undefined ? Number(body.userId) : posts[index].userId,
        };
        posts[index] = updated;
        log(200);
        return sendJson(res, 200, updated);
      }

      if (method === 'DELETE') {
        if (index === -1) {
          log(404);
          return sendJson(res, 404, { error: `Post dengan id ${id} tidak ditemukan` });
        }
        const deleted = posts[index];
        posts.splice(index, 1);
        log(200);
        return sendJson(res, 200, { deleted: true, id: deleted.id });
      }
    }

    log(404);
    return sendJson(res, 404, {
      error: 'Endpoint tidak ditemukan',
      availableEndpoints: [
        'GET /health',
        'GET /posts',
        'GET /posts/:id',
        'POST /posts',
        'PUT /posts/:id',
        'DELETE /posts/:id',
      ],
    });
  } catch (err) {
    log(400);
    return sendJson(res, 400, { error: err.message || 'Bad Request' });
  }
});

server.listen(PORT, HOST, () => {
  console.log('======================================================');
  console.log('  Mock RESTful API Server siap digunakan!');
  console.log(`  URL Lokal       : http://localhost:${PORT}/posts`);
  console.log(`  Android Emulator: http://10.0.2.2:${PORT}/posts`);
  console.log('======================================================');
});
