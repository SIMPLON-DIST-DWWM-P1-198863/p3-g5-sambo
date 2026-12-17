import { useEffect, useState } from "react";
import { Link } from "react-router-dom";
import TrainingCard from "../../components/TrainingCard/TrainingCard";
import trainings from "../../data/trainings";
import type { Training } from "../../types/Training";
import "./HomePage.css";

// Regroupe les séances par jour : { "jeudi 17 décembre": [séance, séance], ... }
const groupByDay = (list: Training[]): Record<string, Training[]> =>
  list.reduce<Record<string, Training[]>>((groups, training) => {
    const day = new Date(training.start_at).toLocaleDateString("fr-FR", {
      weekday: "long",
      day: "numeric",
      month: "long",
    });
    (groups[day] ||= []).push(training);
    return groups;
  }, {});

function HomePage() {
  function HomePage() {
    const [trainings, setTrainings] = useState<Training[]>([]);
    const [isLoading, setIsLoading] = useState(true);
    const [error, setError] = useState<string | null>(null);

    // Au premier affichage, on demande les séances à l'API
    useEffect(() => {
      fetch(`${import.meta.env.VITE_API_URL}/api/trainings`)
        .then((response) => {
          if (!response.ok) {
            throw new Error(`Erreur ${response.status}`);
          }
          return response.json();
        })
        .then((data: Training[]) => setTrainings(data))
        .catch(() =>
          setError("Impossible de charger les séances pour le moment."),
        )
        .finally(() => setIsLoading(false));
    }, []);

    const days = groupByDay(trainings);

    const handleReserve = (training: Training) => {
      // À brancher plus tard sur POST /api/reservations
      console.log("Réservation de la séance", training.id);
    };

    return (
      <main>
        <section className="hero">
          <div className="hero-content">
            <h1>Le sambo, debout et au sol</h1>
            <p className="hero-lead">
              Phrase d'accroche du club, à écrire avec lui.
            </p>
            <div className="hero-actions">
              <Link to="/horaires" className="btn btn-hero">
                Voir les horaires
              </Link>
              <Link to="/contact" className="btn btn-hero-outline">
                Nous contacter
              </Link>
            </div>
          </div>
          <div className="hero-image">
            {/* À remplacer par <img src="..." alt="Combattants du club pendant un entraînement" /> */}
            <span>Photo du club en action</span>
          </div>
        </section>

        <section className="next-trainings">
          <h2>Prochaines séances</h2>

          {isLoading && (
            <p className="trainings-message">Chargement des séances…</p>
          )}
          {error && (
            <p className="trainings-message trainings-error">{error}</p>
          )}
          {!isLoading && !error && trainings.length === 0 && (
            <p className="trainings-message">
              Aucune séance prévue pour le moment.
            </p>
          )}

          {Object.entries(days).map(([day, list]) => (
            <div key={day} className="day-group">
              <h3 className="day-title">
                {day.charAt(0).toUpperCase() + day.slice(1)}
              </h3>
              <div className="day-list">
                {list.map((training) => (
                  <TrainingCard
                    key={training.id}
                    training={training}
                    onReserve={handleReserve}
                  />
                ))}
              </div>
            </div>
          ))}

          <Link to="/horaires" className="btn btn-secondary">
            Voir tous les horaires
          </Link>
        </section>
      </main>
    );
  }
}

export default HomePage;
