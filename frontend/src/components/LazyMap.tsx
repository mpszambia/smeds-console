import { Loader } from '@mantine/core';
import { lazy, Suspense, type ComponentProps } from 'react';

/** MapLibre is large; load it only when a map is shown. */
const MapView = lazy(() => import('./MapView'));

export function LazyMap(props: ComponentProps<typeof MapView>) {
  return (
    <Suspense fallback={<div style={{ height: '100%', display: 'grid', placeItems: 'center' }}><Loader size="sm" color="smedsRed" /></div>}>
      <MapView {...props} />
    </Suspense>
  );
}
