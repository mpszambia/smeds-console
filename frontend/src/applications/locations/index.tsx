import { Route, Routes } from 'react-router-dom';
import { DashboardPage } from './DashboardPage';
import { ListPage } from './ListPage';
import { RecordPage } from './RecordPage';

/** Locations. Addresses inside /app/<module>/locations: (none) dashboard · list · <id> record and its views. */
export function LocationsApp() {
  return (
    <Routes>
      <Route index element={<DashboardPage />} />
      <Route path="list" element={<ListPage />} />
      <Route path=":id/*" element={<RecordPage />} />
    </Routes>
  );
}
