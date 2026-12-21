import { Route, Routes } from 'react-router-dom';
import { DashboardPage } from './DashboardPage';
import { ImportPage } from './ImportPage';
import { ListPage } from './ListPage';
import { RecordPage } from './RecordPage';

/**
 * Farmers. Addresses inside /app/<module>/farmers:
 *   (none) dashboard · list · <id> record (tabs: purchases, sales, schemes, cards, assets, activity, account) · import
 */
export function FarmersApp() {
  return (
    <Routes>
      <Route index element={<DashboardPage />} />
      <Route path="list" element={<ListPage />} />
      <Route path="import" element={<ImportPage />} />
      <Route path=":id/*" element={<RecordPage />} />
    </Routes>
  );
}
