import { Route, Routes } from 'react-router-dom';
import { DashboardPage } from './DashboardPage';
import { ListPage } from './ListPage';
import { RecordPage } from './RecordPage';

/**
 * Farmers. Addresses inside /app/<module>/farmers:
 *   (none) dashboard · list · <id> record (tabs: purchases, sales, schemes, cards, assets, account, dashboard; edit)
 */
export function FarmersApp() {
  return (
    <Routes>
      <Route index element={<DashboardPage />} />
      <Route path="list" element={<ListPage />} />
      <Route path=":id/*" element={<RecordPage />} />
    </Routes>
  );
}
