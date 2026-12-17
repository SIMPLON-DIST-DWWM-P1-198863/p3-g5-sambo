import express from "express";
import { config } from "dotenv";
import cors from "cors";
import { db } from "./db.js";

config();
const PORT = process.env.API_PORT;
const app = express();
app.use(cors());
app.use(express.json());

app.get("/", async (req, res) => {
  const { rows } = await db.query("SELECT 1+1;");
  res.json(rows);
});

app.listen(PORT, () => {
  console.log(`API available on http://localhost:${PORT} !`);
});

// Les séances à venir, avec le nom de l'entraîneur et les places restantes
app.get("/api/trainings", async (req, res) => {
  try {
    const { rows } = await db.query(`
      SELECT
        t.id,
        t.title,
        t.discipline,
        t.level,
        t.start_at,
        t.end_at,
        c.firstname || ' ' || c.lastname AS coach,
        (t.capacity - COUNT(r.id) FILTER (WHERE r.status = 'confirmed'))::int AS remaining_places
      FROM trainings t
      JOIN coaches c ON c.id = t.coach_id
      LEFT JOIN reservations r ON r.training_id = t.id
      WHERE t.start_at > NOW()
      GROUP BY t.id, c.id
      ORDER BY t.start_at;
    `);
    res.json(rows);
  } catch (error) {
    console.error(error);
    res.status(500).json({ message: "Impossible de récupérer les séances" });
  }
});
