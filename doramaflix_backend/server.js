const express = require('express');
const { Pool } = require('pg');
const cors = require('cors');

const app = express();
const port = 8080;

app.use(cors());
app.use(express.json());

const pool = new Pool({
  user: 'postgres',
  host: 'localhost',
  database: 'doramaflix_db',
  password: 'mypassword',
  port: 5432,
});

// --- РЕГИСТРАЦИЯ ---
app.post('/api/register', async (req, res) => {
  const { username, email, password } = req.body;
  try {
    const userResult = await pool.query(
      'INSERT INTO users (username, email, password) VALUES ($1, $2, $3) RETURNING id, username, role',
      [username, email, password]
    );
    res.json({ success: true, user: userResult.rows[0] });
  } catch (error) {
    console.error('Ошибка регистрации:', error.message);
    res.status(500).json({ success: false, error: error.message });
  }
});

// --- ВХОД ---
app.post('/api/login', async (req, res) => {
  const { email, password } = req.body;
  try {
    const userResult = await pool.query(
      'SELECT id, username, email, password, role FROM users WHERE email = $1',
      [email]
    );
    if (userResult.rows.length > 0) {
      const user = userResult.rows[0];
      if (user.password === password) {
        delete user.password;
        res.json({ success: true, user: user });
      } else {
        res.status(401).json({ success: false, error: 'Неверный пароль' });
      }
    } else {
      res.status(404).json({ success: false, error: 'Пользователь не найден' });
    }
  } catch (error) {
    res.status(500).json({ success: false, error: error.message });
  }
});

// --- ИЗБРАННОЕ (FAVORITES) ---
// Добавить или удалить из избранного
app.post('/api/favorites/toggle', async (req, res) => {
  const { userId, dramaId } = req.body;
  try {
    const check = await pool.query('SELECT * FROM favorites WHERE user_id = $1 AND drama_id = $2', [userId, dramaId]);
    if (check.rows.length > 0) {
      await pool.query('DELETE FROM favorites WHERE user_id = $1 AND drama_id = $2', [userId, dramaId]);
      res.json({ success: true, status: 'removed' });
    } else {
      await pool.query('INSERT INTO favorites (user_id, drama_id) VALUES ($1, $2)', [userId, dramaId]);
      res.json({ success: true, status: 'added' });
    }
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
});

// Получить все избранные дорамы пользователя
app.get('/api/favorites/:userId', async (req, res) => {
  try {
    const result = await pool.query(`
      SELECT d.*, 
      COALESCE((SELECT json_agg(DISTINCT g.name) FROM drama_genres dg JOIN genres g ON dg.genre_id = g.id WHERE dg.drama_id = d.id), '[]') as genres
      FROM dramas d 
      JOIN favorites f ON d.id = f.drama_id 
      WHERE f.user_id = $1`, [req.params.userId]);
    res.json(result.rows);
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
});

// --- ИСТОРИЯ ПРОСМОТРОВ (WATCH HISTORY) ---
// Добавить в историю
app.post('/api/history/add', async (req, res) => {
  const { userId, dramaId } = req.body;
  try {
    // Удаляем старую запись, чтобы новая была первой в списке
    await pool.query('DELETE FROM watch_history WHERE user_id = $1 AND drama_id = $2', [userId, dramaId]);
    await pool.query('INSERT INTO watch_history (user_id, drama_id) VALUES ($1, $2)', [userId, dramaId]);
    res.json({ success: true });
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
});

// Получить историю просмотров
app.get('/api/history/:userId', async (req, res) => {
  try {
    const result = await pool.query(`
      SELECT d.* FROM dramas d 
      JOIN watch_history h ON d.id = h.drama_id 
      WHERE h.user_id = $1 
      ORDER BY h.watched_at DESC`, [req.params.userId]);
    res.json(result.rows);
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
});

// --- ДОРАМЫ (ОСНОВНОЕ) ---
app.get('/api/dramas', async (req, res) => {
  try {
    const dramasResult = await pool.query(`
      SELECT 
        d.id, d.title, d.poster, d.year, d.description,
        COALESCE((SELECT json_agg(DISTINCT g.name) FROM drama_genres dg JOIN genres g ON dg.genre_id = g.id WHERE dg.drama_id = d.id), '[]') as genres,
        COALESCE((SELECT json_agg(json_build_object('number', e.number, 'youtube_id', e.youtube_id, 'duration', e.duration, 'title', e.title) ORDER BY e.number) FROM episodes e WHERE e.drama_id = d.id), '[]') as episodes
      FROM dramas d
      ORDER BY d.id DESC
    `);
    res.json(dramasResult.rows);
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
});

app.post('/api/dramas', async (req, res) => {
  try {
    const { title, poster, year, description, genres, episodes } = req.body;
    const dramaResult = await pool.query(
      'INSERT INTO dramas (title, poster, year, description) VALUES ($1, $2, $3, $4) RETURNING id',
      [title, poster, year, description]
    );
    const dramaId = dramaResult.rows[0].id;
    for (const genreName of genres) {
      const genreResult = await pool.query('SELECT id FROM genres WHERE name = $1', [genreName]);
      if (genreResult.rows.length > 0) {
        await pool.query('INSERT INTO drama_genres (drama_id, genre_id) VALUES ($1, $2)', [dramaId, genreResult.rows[0].id]);
      }
    }
    for (const episode of episodes) {
      await pool.query(
        'INSERT INTO episodes (drama_id, number, youtube_id, duration, title) VALUES ($1, $2, $3, $4, $5)',
        [dramaId, episode.number, episode.youtube_id, episode.duration || null, episode.title || null]
      );
    }
    res.json({ success: true });
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
});
// --- АДМИН: ПОЛЬЗОВАТЕЛИ ---

// Получить всех пользователей
app.get('/api/users', async (req, res) => {
  try {
    const result = await pool.query('SELECT id, username, email, role FROM users ORDER BY id DESC');
    res.json(result.rows);
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
});

// Удалить пользователя
app.delete('/api/users/:id', async (req, res) => {
  const { id } = req.params;
  try {
    // Сначала удаляем зависимости пользователя (избранное и историю)
    await pool.query('DELETE FROM favorites WHERE user_id = $1', [id]);
    await pool.query('DELETE FROM watch_history WHERE user_id = $1', [id]);
    // Затем самого пользователя
    await pool.query('DELETE FROM users WHERE id = $1', [id]);
    res.json({ success: true });
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
});

// --- АДМИН: ДОРАМЫ ---

// Удалить дораму целиком
app.delete('/api/dramas/:id', async (req, res) => {
  const { id } = req.params;
  try {
    // 1. Удаляем серии
    await pool.query('DELETE FROM episodes WHERE drama_id = $1', [id]);
    // 2. Удаляем связи с жанрами
    await pool.query('DELETE FROM drama_genres WHERE drama_id = $1', [id]);
    // 3. Удаляем из избранного и истории всех юзеров
    await pool.query('DELETE FROM favorites WHERE drama_id = $1', [id]);
    await pool.query('DELETE FROM watch_history WHERE drama_id = $1', [id]);
    // 4. Удаляем саму дораму
    await pool.query('DELETE FROM dramas WHERE id = $1', [id]);
    
    res.json({ success: true });
  } catch (error) {
    console.error(error);
    res.status(500).json({ error: error.message });
  }
});

// Удалить одну серию
app.delete('/api/dramas/:id/episodes/:number', async (req, res) => {
  const { id, number } = req.params;
  try {
    await pool.query('DELETE FROM episodes WHERE drama_id = $1 AND number = $2', [id, number]);
    res.json({ success: true });
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
});

app.listen(port, '0.0.0.0', () => {
  console.log(`🚀 Сервер готов к работе!`);
  console.log(`Проверьте тут: http://172.20.10.2:${port}/api/dramas`);
  });