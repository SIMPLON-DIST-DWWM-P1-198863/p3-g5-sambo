import type { Training } from "../types/Training";

// Données en dur en attendant l'API (GET /api/trainings).
// Les dates sont calculées à partir d'aujourd'hui pour rester "à venir".
const at = (days: number, hour: number, minute = 0): string => {
  const date = new Date();
  date.setDate(date.getDate() + days);
  date.setHours(hour, minute, 0, 0);
  return date.toISOString();
};

const trainings: Training[] = [
  {
    id: 1,
    title: "Sambo sportif - Projections",
    discipline: "sportif",
    level: "Tous niveaux",
    start_at: at(1, 19),
    end_at: at(1, 20, 30),
    coach: "Sarah Moreau",
    remaining_places: 18,
  },
  {
    id: 2,
    title: "Sambo combat - Sparring",
    discipline: "combat",
    level: "Confirmé",
    start_at: at(1, 20, 30),
    end_at: at(1, 22),
    coach: "Dmitri Volkov",
    remaining_places: 0,
  },
  {
    id: 3,
    title: "Initiation débutants",
    discipline: "sportif",
    level: "Débutant",
    start_at: at(2, 18),
    end_at: at(2, 19),
    coach: "Karim Lefèvre",
    remaining_places: 1,
  },
];

export default trainings;
