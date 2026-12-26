import { useEffect, useState } from "react";
import type { ParsedRoute, RouteName } from "../types";

const routeNames: RouteName[] = [
  "home",
  "learning",
  "ai",
  "schedule",
  "community",
  "profile",
  "admin"
];

export function parseHashRoute(hash: string): ParsedRoute {
  const raw = hash.replace(/^#/, "") || "/";
  const [pathPart, queryPart = ""] = raw.split("?");
  const normalized = pathPart === "" ? "/" : pathPart;
  const segment = normalized.replace(/^\//, "").split("/")[0] || "home";
  const name = routeNames.includes(segment as RouteName) ? (segment as RouteName) : "home";
  return {
    name,
    path: normalized,
    params: new URLSearchParams(queryPart)
  };
}

export function navigate(path: string): void {
  const normalized = path.startsWith("/") ? path : `/${path}`;
  window.location.hash = normalized;
}

export function useHashRoute(): ParsedRoute {
  const [route, setRoute] = useState<ParsedRoute>(() => parseHashRoute(window.location.hash));

  useEffect(() => {
    const onChange = () => {
      setRoute(parseHashRoute(window.location.hash));
      window.scrollTo({ top: 0 });
    };
    window.addEventListener("hashchange", onChange);
    return () => window.removeEventListener("hashchange", onChange);
  }, []);

  return route;
}
