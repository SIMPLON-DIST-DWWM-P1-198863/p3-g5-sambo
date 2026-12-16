export type Training = {
  id: number;
  title: string;
  discipline: "sportif" | "combat";
  level: string;
  start_at: string;
  end_at: string;
  coach: string;
  remaining_places: number;
};
