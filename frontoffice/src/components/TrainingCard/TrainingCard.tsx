import type { Training } from "../../types/Training";
import "./TrainingCard.css";

type TrainingCardProps = {
  training: Training;
  onReserve: (training: Training) => void;
};

// Un libellé pour chaque discipline du type Training.
// Si une discipline manque ici, TypeScript affiche une erreur.
const disciplineLabels: Record<Training["discipline"], string> = {
  sportif: "Sportif",
  combat: "Combat",
  defense: "Défense",
};

const formatHour = (date: string): string =>
  new Date(date)
    .toLocaleTimeString("fr-FR", { hour: "2-digit", minute: "2-digit" })
    .replace(":", "h");

function TrainingCard({ training, onReserve }: TrainingCardProps) {
  const {
    title,
    discipline,
    level,
    start_at,
    end_at,
    coach,
    remaining_places,
  } = training;
  const isFull = remaining_places <= 0;

  return (
    <article className="training-card">
      <div>
        <p className="training-start">{formatHour(start_at)}</p>
        <p className="training-muted">à {formatHour(end_at)}</p>
      </div>

      <div>
        <h3 className="training-title">{title}</h3>
        <p className="training-muted">Entraîneur : {coach}</p>
      </div>

      <div className="training-tags">
        <span className={`tag tag-${discipline}`}>
          {disciplineLabels[discipline]}
        </span>
        <span className="tag">{level}</span>
      </div>

      <p className="training-muted">
        {remaining_places}{" "}
        {remaining_places > 1 ? "places restantes" : "place restante"}
      </p>

      <button
        className="btn btn-primary"
        disabled={isFull}
        onClick={() => onReserve(training)}
      >
        {isFull ? "Complet" : "Réserver"}
      </button>
    </article>
  );
}

export default TrainingCard;
