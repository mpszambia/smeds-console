import { Route, Routes } from 'react-router-dom';
import { DashboardPage } from './DashboardPage';
import { ListPage } from './ListPage';
import { RecordPage } from './RecordPage';

/** Contracts. Addresses inside /app/<module>/contracts: (none) dashboard · list · <id> record and its views. */
export function ContractsApp() {
  return (
    <Routes>
      <Route index element={<DashboardPage />} />
      <Route path="list" element={<ListPage />} />
      <Route path=":id/*" element={<RecordPage />} />
    </Routes>
  );
}
