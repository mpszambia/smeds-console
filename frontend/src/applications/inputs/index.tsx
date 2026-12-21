import { Route, Routes } from 'react-router-dom';
import { DashboardPage } from './DashboardPage';
import { ListPage } from './ListPage';
import { RecordPage } from './RecordPage';

/** Inputs. Addresses inside /app/<module>/inputs: (none) dashboard · list · <id> record and its views. */
export function InputsApp() {
  return (
    <Routes>
      <Route index element={<DashboardPage />} />
      <Route path="list" element={<ListPage />} />
      <Route path=":id/*" element={<RecordPage />} />
    </Routes>
  );
}
