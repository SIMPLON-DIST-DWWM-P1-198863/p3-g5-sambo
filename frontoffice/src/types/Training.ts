export type Training = {
  id: number;
  title: string;
  discipline: "sportif" | "combat" | "defense";
  level: string;
  start_at: string;
  end_at: string;
  coach: string;
  remaining_places: number;
};
