"use client";

// The official Spotify player for one track, kept off-screen and driven
// through Spotify's iFrame API by the notch demo's Now Playing controls. Nothing
// loads until someone presses play in the demo, so the page itself
// still sets no cookies and contacts no one but Vercel; once loaded, the player
// is Spotify's (its own cookies and terms). Visitors who aren't signed in to
// Spotify hear a 30-second preview.

export const SPOTIFY_TRACK_ID = "0uMZbmAAgOhdMrv25iPEH6"; // "Goth" by Sidewalks and Skeletons
export const SPOTIFY_TITLE = "Goth";
export const SPOTIFY_ARTIST = "Sidewalks and Skeletons";
export const SPOTIFY_ART = "radial-gradient(circle at 50% 70%,#f4a6ff 0%,#9b3fb5 35%,#14051c 80%)";

// ---------- shared controller (one per page) ----------

export type SpotifyState = { loaded: boolean; paused: boolean; position: number; duration: number }; // seconds

type Controller = {
  play: () => void;
  pause: () => void;
  resume: () => void;
  togglePlay: () => void;
  seek: (seconds: number) => void;
  addListener: (event: string, cb: (e: { data: { isPaused: boolean; position: number; duration: number } }) => void) => void;
};
type IFrameAPI = {
  createController: (el: HTMLElement, opts: Record<string, unknown>, cb: (c: Controller) => void) => void;
};

let state: SpotifyState = { loaded: false, paused: true, position: 0, duration: 0 };
const listeners = new Set<(s: SpotifyState) => void>();
let controller: Controller | null = null;
let starting: Promise<Controller> | null = null;
let wantPlay = false;
let started = false;

function emit(patch: Partial<SpotifyState>) {
  state = { ...state, ...patch };
  listeners.forEach((l) => l(state));
}

function loadApi(): Promise<IFrameAPI> {
  const w = window as unknown as { onSpotifyIframeApiReady?: (api: IFrameAPI) => void; __spotifyApi?: IFrameAPI };
  if (w.__spotifyApi) return Promise.resolve(w.__spotifyApi);
  return new Promise((resolve) => {
    w.onSpotifyIframeApiReady = (api) => {
      w.__spotifyApi = api;
      resolve(api);
    };
    const s = document.createElement("script");
    s.src = "https://open.spotify.com/embed/iframe-api/v1";
    s.async = true;
    document.body.appendChild(s);
  });
}

function start(): Promise<Controller> {
  if (controller) return Promise.resolve(controller);
  if (starting) return starting;
  emit({ loaded: true });
  starting = loadApi().then(
    (api) =>
      new Promise<Controller>((resolve) => {
        // Invisible but inside the viewport: browsers throttle iframes that are
        // off-screen or display:none, and Spotify's player then won't start.
        const box = document.createElement("div");
        box.setAttribute("aria-hidden", "true");
        box.style.cssText = "position:fixed;left:0;bottom:0;width:300px;height:152px;opacity:0.001;pointer-events:none;z-index:-1;";
        const target = document.createElement("div");
        box.appendChild(target);
        document.body.appendChild(box);
        api.createController(target, { uri: `spotify:track:${SPOTIFY_TRACK_ID}`, width: "100%", height: 152, theme: "dark" }, (c) => {
          controller = c;
          c.addListener("ready", () => {
            if (wantPlay) c.play();
          });
          c.addListener("playback_update", (e) => {
            if (!e.data.isPaused) started = true;
            emit({ paused: e.data.isPaused, position: e.data.position / 1000, duration: e.data.duration / 1000 });
          });
          resolve(c);
        });
      }),
  );
  return starting;
}

export const spotify = {
  get: () => state,
  subscribe(l: (s: SpotifyState) => void) {
    listeners.add(l);
    return () => void listeners.delete(l);
  },
  play() {
    wantPlay = true;
    // resume() does nothing before the first play, so start with play().
    if (controller) (started ? controller.resume() : controller.play());
    else void start();
  },
  pause() {
    wantPlay = false;
    controller?.pause();
  },
  toggle() {
    if (state.paused) spotify.play();
    else spotify.pause();
  },
  seek(seconds: number) {
    controller?.seek(Math.max(0, seconds));
  },
};
