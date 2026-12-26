import { StrictMode } from "react";
import { createRoot } from "react-dom/client";
import App from "./App";
import "./styles/index.css";
import { registerPwa } from "./services/pwa";

const rootElement = document.getElementById("root");

if (!rootElement) {
  throw new Error("Study OSの表示先が見つかりませんでした。");
}

registerPwa();

createRoot(rootElement).render(
  <StrictMode>
    <App />
  </StrictMode>
);
