import express from "express";
import { config } from "dotenv";
import cors from "cors";
import { db } from "./db.js";

config();
const { API_PORT, DB_HOST, DB_PORT, DB_USER, DB_PASSWORD, DB_DATABASE } =
  process.env;
const PORT = API_PORT;
const app = express();
app.use(cors());

app.get("/", async (req, res) => {
  const { rows } = await db.query("SELECT 1+1;");
  res.json(rows);
});

app.listen(PORT, () => {
  console.log(`API available on http://localhost:${PORT} !`);
});
