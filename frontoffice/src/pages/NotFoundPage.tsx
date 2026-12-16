import { Link } from "react-router-dom";

function NotFoundPage() {
  return (
    <main>
      <h1>Page introuvable</h1>
      <Link to="/">Retour à l'accueil</Link>
    </main>
  );
}

export default NotFoundPage;
