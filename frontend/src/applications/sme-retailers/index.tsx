import { Route, Routes } from 'react-router-dom';
import { DashboardPage } from './DashboardPage';
import { ListPage } from './ListPage';
import { RecordPage } from './RecordPage';

/**
 * SME Retailers (legacy: Agro-Dealers). Addresses, inside /app/<module>/sme-retailers:
 *   (none) dashboard · list · <id> record (tabs: farmers, products, dashboard, purchases)
 */
export function SmeRetailersApp() {
  return (
    <Routes>
      <Route index element={<DashboardPage />} />
      <Route path="list" element={<ListPage />} />
      <Route path=":id/*" element={<RecordPage />} />
    </Routes>
  );
}
