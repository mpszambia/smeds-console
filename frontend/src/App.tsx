import { Route, Routes } from 'react-router-dom';
import { SetupCheck } from '@/pages/SetupCheck';
import { SignIn } from '@/pages/SignIn';
import { ComponentsPreview } from '@/pages/ComponentsPreview';
import { Shell } from '@/shell/Shell';
import { ApplicationRoute, FirstModule, ModuleHome } from '@/shell/routes';

export function App() {
  return (
    <Routes>
      <Route path="/_setup" element={<SetupCheck />} />
      <Route path="/sign-in" element={<SignIn />} />
      <Route element={<Shell />}>
        <Route index element={<FirstModule />} />
        <Route path="/_preview/*" element={<ComponentsPreview />} />
        <Route path="/:module" element={<ModuleHome />} />
        <Route path="/:module/:app/*" element={<ApplicationRoute />} />
      </Route>
    </Routes>
  );
}
