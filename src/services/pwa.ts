export const PWA_UPDATE_EVENT = "study-os:pwa-update";
export const PWA_INSTALL_EVENT = "study-os:pwa-install-available";

interface BeforeInstallPromptEvent extends Event {
  prompt: () => Promise<void>;
  userChoice: Promise<{ outcome: "accepted" | "dismissed" }>;
}

let deferredInstallPrompt: BeforeInstallPromptEvent | null = null;
let waitingWorker: ServiceWorker | null = null;
let reloading = false;

export function isStandalone(): boolean {
  if (typeof window === "undefined") return false;
  return (
    window.matchMedia("(display-mode: standalone)").matches ||
    (window.navigator as Navigator & { standalone?: boolean }).standalone === true
  );
}

export function isIosSafari(): boolean {
  if (typeof navigator === "undefined") return false;
  return /iPhone|iPad|iPod/.test(navigator.userAgent) && !/CriOS|FxiOS/.test(navigator.userAgent);
}

export function canInstall(): boolean {
  return deferredInstallPrompt !== null;
}

export async function promptInstall(): Promise<boolean> {
  if (!deferredInstallPrompt) return false;
  await deferredInstallPrompt.prompt();
  const choice = await deferredInstallPrompt.userChoice;
  deferredInstallPrompt = null;
  return choice.outcome === "accepted";
}

/** 待機中の新しい版へ切り替えて再読み込みする。 */
export function applyPwaUpdate(): void {
  if (waitingWorker) {
    waitingWorker.postMessage({ type: "SKIP_WAITING" });
  } else {
    window.location.reload();
  }
}

/**
 * Service Worker 登録と更新検知。本番ビルドでのみ登録し、開発中はキャッシュに悩まされない。
 * 更新が待機状態になったら PWA_UPDATE_EVENT を発火して画面側で案内する。
 */
export function registerPwa(): void {
  if (typeof window === "undefined") return;

  window.addEventListener("beforeinstallprompt", (event) => {
    event.preventDefault();
    deferredInstallPrompt = event as BeforeInstallPromptEvent;
    window.dispatchEvent(new CustomEvent(PWA_INSTALL_EVENT));
  });

  if (!import.meta.env.PROD || !("serviceWorker" in navigator)) return;

  navigator.serviceWorker.addEventListener("controllerchange", () => {
    if (reloading) return;
    reloading = true;
    window.location.reload();
  });

  const register = async () => {
    try {
      const registration = await navigator.serviceWorker.register("./sw.js", { scope: "./" });
      const notifyIfWaiting = () => {
        if (registration.waiting && navigator.serviceWorker.controller) {
          waitingWorker = registration.waiting;
          window.dispatchEvent(new CustomEvent(PWA_UPDATE_EVENT));
        }
      };
      notifyIfWaiting();
      registration.addEventListener("updatefound", () => {
        const installing = registration.installing;
        if (!installing) return;
        installing.addEventListener("statechange", () => {
          if (installing.state === "installed") notifyIfWaiting();
        });
      });
      // 開きっぱなしでも新しい版に気づけるよう、定期的に確認する
      window.setInterval(() => void registration.update().catch(() => undefined), 60 * 60 * 1000);
    } catch {
      // SWが使えない環境でもアプリ自体は通常どおり動く
    }
  };

  if (document.readyState === "complete") {
    void register();
  } else {
    window.addEventListener("load", () => void register(), { once: true });
  }
}
