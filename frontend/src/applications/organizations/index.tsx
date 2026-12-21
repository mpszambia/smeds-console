import { Navigate, Route, Routes } from 'react-router-dom';
import { OrgPresetContext, type OrgPreset } from './preset';
import { DashboardPage } from './DashboardPage';
import { ListPage } from './ListPage';
import { RecordPage } from './RecordPage';

/** Organizations. Addresses inside /app/<module>/organizations: (none) dashboard · list · <id> record and its views. */
export function OrganizationsApp() {
  return (
    <Routes>
      <Route index element={<DashboardPage />} />
      <Route path="list" element={<ListPage />} />
      <Route path=":id/*" element={<RecordPage />} />
    </Routes>
  );
}

/** Organizations locked to one type (Suppliers, Off-Takers): list and records only; the list is the landing page. */
export function OrgTypeApp(preset: OrgPreset) {
  return (
    <OrgPresetContext.Provider value={preset}>
      <Routes>
        <Route index element={<Navigate to="list" replace />} />
        <Route path="list" element={<ListPage />} />
        <Route path=":id/*" element={<RecordPage />} />
      </Routes>
    </OrgPresetContext.Provider>
  );
}

export const SuppliersApp = () => (
  <OrgTypeApp type="AIS" title="Suppliers" description="Input suppliers (AIS): seed, fertiliser and chemical companies whose products are sold through SME Retailers" />
);

export const OffTakersApp = () => (
  <OrgTypeApp type="COMMODITY_TRADER" title="Off-Takers" description="Commodity traders and processors that buy produce from beneficiaries and aggregators" />
);
