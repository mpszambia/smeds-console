import { Navigate, useParams } from 'react-router-dom';
import { Text } from '@mantine/core';
import { useMenu } from '@/api/menu';
import { reactApplicationFor } from '@/applications/registry';
import { findApplication, findModule, homeApplication, slugOf } from './menuModel';
import { LegacyFrame } from './LegacyFrame';

/** /app/ → the user's first module. */
export function FirstModule() {
  const menu = useMenu();
  const first = menu.data?.[0];
  return first ? <Navigate to={`/${first.code}`} replace /> : <Text p="lg">You have no modules assigned. Ask an administrator for access.</Text>;
}

/** /app/<module> → that module's Home application. */
export function ModuleHome() {
  const menu = useMenu();
  const { module: code } = useParams();
  const module = findModule(menu.data, code);
  if (!module) return <NoAccess />;
  return <Navigate to={`/${module.code}/${slugOf(homeApplication(module).name)}`} replace />;
}

/** /app/<module>/<application>/... → the React page if ported, otherwise the legacy page. */
export function ApplicationRoute() {
  const menu = useMenu();
  const { module: code, app: slug } = useParams();
  const module = findModule(menu.data, code);
  const app = findApplication(module, slug);
  if (!module || !app) return <NoAccess />;
  const ReactPage = reactApplicationFor(module.code, slugOf(app.name));
  return ReactPage ? <ReactPage /> : <LegacyFrame app={app} />;
}

function NoAccess() {
  return <Text p="lg" c="dimmed">This page does not exist, or your role does not give access to it.</Text>;
}
