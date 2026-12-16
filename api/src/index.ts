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
