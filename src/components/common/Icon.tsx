export type IconName = "home" | "book" | "spark" | "calendar" | "users" | "user" | "shield" | "moon" | "sun";

const paths: Record<IconName, string> = {
  home: "M3 11.5 12 4l9 7.5V21h-6v-6H9v6H3v-9.5Z",
  book: "M5 4h11a3 3 0 0 1 3 3v13H8a3 3 0 0 1-3-3V4Zm0 13a3 3 0 0 1 3-3h11",
  spark: "M12 3l1.7 5.3L19 10l-5.3 1.7L12 17l-1.7-5.3L5 10l5.3-1.7L12 3Zm7 11 .8 2.2L22 17l-2.2.8L19 20l-.8-2.2L16 17l2.2-.8L19 14Z",
  calendar: "M5 5h14a2 2 0 0 1 2 2v12a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2V7a2 2 0 0 1 2-2Zm0 5h16M8 3v4m8-4v4",
  users: "M16 19c0-2.2-1.8-4-4-4s-4 1.8-4 4m8 0h3c0-1.9-1.3-3.5-3-3.9M9 8a3 3 0 1 1 6 0 3 3 0 0 1-6 0Zm7.5-2.7a3 3 0 0 1 0 5.4M7.5 5.3a3 3 0 0 0 0 5.4",
  user: "M12 12a4 4 0 1 0 0-8 4 4 0 0 0 0 8Zm-7 9c.8-3.6 3.6-5.5 7-5.5s6.2 1.9 7 5.5",
  shield: "M12 3 5 5.8v5.4c0 4.6 2.9 7.8 7 9.8 4.1-2 7-5.2 7-9.8V5.8L12 3Zm-3 9 2 2 4-4",
  moon: "M20 15.5A8.5 8.5 0 0 1 8.5 4 8.5 8.5 0 1 0 20 15.5Z",
  sun: "M12 17a5 5 0 1 0 0-10 5 5 0 0 0 0 10ZM12 2v2m0 16v2M4.9 4.9l1.4 1.4m11.4 11.4 1.4 1.4M2 12h2m16 0h2M4.9 19.1l1.4-1.4M17.7 6.3l1.4-1.4"
};

export function Icon({ name, className = "h-5 w-5" }: { name: IconName; className?: string }) {
  return (
    <svg
      className={className}
      viewBox="0 0 24 24"
      fill="none"
      stroke="currentColor"
      strokeWidth="1.8"
      strokeLinecap="round"
      strokeLinejoin="round"
      aria-hidden="true"
    >
      <path d={paths[name]} />
    </svg>
  );
}
