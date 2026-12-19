import { Loader } from '@mantine/core';
import { useEffect, useRef, useState } from 'react';

type LegacyHost = Window & Record<string, unknown>;
const PROGRESS_ON = ['applicationProgressOn', 'moduleProgressOn', 'progressOn'];
const PROGRESS_OFF = ['applicationProgressOff', 'moduleProgressOff', 'progressOff'];

/** Functions legacy pages call on the page around them; they drive this frame's loading indicator. */
function installLegacyHostFunctions(setBusy: (busy: boolean) => void) {
  const host = window as unknown as LegacyHost;
  for (const name of PROGRESS_ON) host[name] = () => setBusy(true);
  for (const name of PROGRESS_OFF) host[name] = () => setBusy(false);
  return () => {
    for (const name of [...PROGRESS_ON, ...PROGRESS_OFF]) delete host[name];
  };
}

/** DHTMLX layouts size themselves from their window and only re-measure on a resize event. */
function remeasure(frame: HTMLIFrameElement | null) {
  try {
    frame?.contentWindow?.dispatchEvent(new Event('resize'));
  } catch {
    /* another origin: nothing to do */
  }
}

/**
 * A legacy DHTMLX page shown inside the new console (same server and session). Fills its container;
 * onBusy reports the page's loading state.
 */
export function LegacyEmbed({ url, title, onBusy, prime }:
  { url: string; title: string; onBusy?: (busy: boolean) => void; prime?: string }) {
  const frame = useRef<HTMLIFrameElement>(null);
  const [busy, setBusyState] = useState(true);
  // Some legacy pages read their record from the session, which a parent page sets. `prime` is that
  // parent page: it is requested (and its output discarded) before the frame loads.
  const [primed, setPrimed] = useState(!prime);
  useEffect(() => {
    if (!prime) return;
    let live = true;
    setPrimed(false);
    fetch(prime, { credentials: 'same-origin' }).catch(() => undefined).finally(() => live && setPrimed(true));
    return () => { live = false; };
  }, [prime]);
  const setBusy = (b: boolean) => {
    setBusyState(b);
    onBusy?.(b);
  };

  useEffect(() => installLegacyHostFunctions(setBusy), []); // eslint-disable-line react-hooks/exhaustive-deps

  useEffect(() => {
    const el = frame.current;
    if (!el) return;
    const observer = new ResizeObserver(() => remeasure(el));
    observer.observe(el);
    return () => observer.disconnect();
  }, [url, primed]);

  const onLoad = () => {
    setBusy(false);
    remeasure(frame.current);
    window.setTimeout(() => remeasure(frame.current), 150);
    window.setTimeout(() => remeasure(frame.current), 600);
  };

  return (
    <div style={{ position: 'relative', flex: 1, minHeight: 0, display: 'flex' }}>
      {busy && !onBusy && <Loader size="sm" color="smedsRed" style={{ position: 'absolute', top: 12, right: 12 }} aria-label="Loading" />}
      {primed && <iframe ref={frame} key={url} src={url} title={title} onLoad={onLoad}
              style={{ flex: 1, minHeight: 0, width: '100%', border: 0, background: '#FFFFFF', display: 'block' }} />}
    </div>
  );
}
