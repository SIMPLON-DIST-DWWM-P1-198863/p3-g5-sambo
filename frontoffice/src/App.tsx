import { Routes, Route } from "react-router-dom";
import HomePage from "./pages/HomePage/HomePage";
import SchedulePage from "./pages/SchedulePage";
import CoachesPage from "./pages/CoachesPage";
import PricingPage from "./pages/PricingPage";
import BlogPage from "./pages/BlogPage";
import ContactPage from "./pages/ContactPage";
import NotFoundPage from "./pages/NotFoundPage";

function App() {
  return (
    <Routes>
      <Route path="/" element={<HomePage />} />
      <Route path="/horaires" element={<SchedulePage />} />
      <Route path="/entraineurs" element={<CoachesPage />} />
      <Route path="/tarifs" element={<PricingPage />} />
      <Route path="/blog" element={<BlogPage />} />
      <Route path="/contact" element={<ContactPage />} />
      <Route path="*" element={<NotFoundPage />} />
    </Routes>
  );
}

export default App;
