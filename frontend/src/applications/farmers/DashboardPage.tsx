import { Text } from '@mantine/core';
import { createColumnHelper } from '@tanstack/react-table';
import { useMemo } from 'react';
import { BarList, ChartPanel, compact, MonthBars } from '@/components/Charts';
import { DataTable } from '@/components/DataTable';
import { FigureTile } from '@/components/FigureTile';
import { Page, PageHeader } from '@/components/Page';
import { formatDate } from '@/lib/format';
import { useSummary, type FarmerRow } from './api';
import { AppViews, FarmerLink, genderLabel, useBase } from './shared';

const col = createColumnHelper<FarmerRow>();
const n = (v: number | undefined) => (v === undefined ? '…' : v.toLocaleString('en-GB'));
const pct = (part: number, whole: number) => (whole ? `${Math.round((part / whole) * 100)}%` : '–');

/** Farmers › Dashboard. Figures and bars open the list behind them. */
export function DashboardPage() {
  const base = useBase();
  const s = useSummary();
  const d = s.data;

  const columns = useMemo(() => [
    col.accessor('name', { header: 'Beneficiary', meta: { width: '26%' }, cell: (c) => <FarmerLink id={c.row.original.id} name={c.getValue()} /> }),
    col.accessor('gender', { header: 'Gender', meta: { width: '10%' }, cell: (c) => genderLabel(c.getValue()) }),
    col.accessor((r) => r.district ?? r.town ?? '–', { id: 'district', header: 'District', meta: { width: '16%' } }),
    col.accessor((r) => r.organization ?? r.registeredAt ?? '–', { id: 'org', header: 'Member organisation', meta: { width: '24%' } }),
    col.accessor('registered', { header: 'Registered', meta: { width: '12%', nowrap: true }, cell: (c) => formatDate(c.getValue()) }),
  ], []);

  const genders = d?.byGender.map((g) => ({
    label: genderLabel(g.label === 'Not recorded' ? undefined : g.label).replace('–', 'Not recorded'),
    count: g.count,
    to: g.label === 'Not recorded' ? undefined : `${base}/list?gender=${encodeURIComponent(g.label)}`,
  }));
  const districts = d?.byDistrict.map((x) => ({
    ...x, to: x.label === 'Not recorded' ? undefined : `${base}/list?district=${encodeURIComponent(x.label)}`,
  }));

  return (
    <Page>
      <PageHeader title="Beneficiaries" description="Beneficiaries registered on SMEDS, their schemes, cards, purchases and sales" beside={<AppViews />} />
      {s.isError && <Text c="red">Could not load the dashboard: {(s.error as Error).message}</Text>}

      <div style={{ flex: '0 0 auto', display: 'grid', gridTemplateColumns: 'repeat(auto-fit, minmax(170px, 1fr))', gap: 12 }}>
        <FigureTile label="Registered" value={n(d?.registered)} note={d ? `${n(d.registeredThisYear)} registered this year` : undefined} to={`${base}/list`} />
        <FigureTile label="Active" value={n(d?.active)} note={d ? `${pct(d.active, d.registered)} of registered` : undefined} to={`${base}/list?status=active`} />
        <FigureTile label="With a card" value={n(d?.withCards)} note={d ? `${pct(d.withCards, d.registered)} of registered` : undefined} />
        <FigureTile label="Bought inputs, last 90 days" value={n(d?.buyersLast90Days)} note="beneficiaries with a retail purchase" />
      </div>

      <div style={{ flex: '0 0 auto', display: 'grid', gridTemplateColumns: 'repeat(auto-fit, minmax(250px, 1fr))', gap: 12 }}>
        <ChartPanel title="Beneficiaries by district">
          <BarList bars={districts} max={7} otherNoun="districts" />
        </ChartPanel>
        <ChartPanel title="Beneficiaries by province">
          <BarList bars={d?.byProvince} max={7} otherNoun="provinces" />
          <Text fw={600} fz={13} mt={12} mb={6}>By gender</Text>
          <BarList bars={genders} max={4} otherNoun="values" />
        </ChartPanel>
        <ChartPanel title="Registrations by month">
          <MonthBars months={12} format={compact} empty="No registrations in the last 12 months."
                     points={d?.registrationsByMonth.map((m) => ({ month: m.month, value: m.count }))} />
        </ChartPanel>
      </div>

      <DataTable label="Recently registered" isActive={(r) => r.active} data={d?.recentlyRegistered ?? []} columns={columns} getRowId={(r) => String(r.id)}
                 loading={s.isLoading} footer="10 most recently registered beneficiaries" />
    </Page>
  );
}
