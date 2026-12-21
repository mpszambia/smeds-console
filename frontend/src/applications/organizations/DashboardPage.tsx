import { Text } from '@mantine/core';
import { createColumnHelper } from '@tanstack/react-table';
import { useMemo } from 'react';
import { BarList, ChartPanel, compact, MonthBars } from '@/components/Charts';
import { DataTable } from '@/components/DataTable';
import { FigureTile } from '@/components/FigureTile';
import { Page, PageHeader } from '@/components/Page';
import { formatDate } from '@/lib/format';
import { typeLabel, useSummary, type OrgRow } from './api';
import { AppViews, OrgLink, useBase } from './shared';

const col = createColumnHelper<OrgRow>();
const n = (v: number | undefined) => (v === undefined ? '…' : v.toLocaleString('en-GB'));

/** Organizations › Dashboard. Figures and bars open the list behind them. */
export function DashboardPage() {
  const base = useBase();
  const s = useSummary();
  const d = s.data;

  const columns = useMemo(() => [
    col.accessor('name', { header: 'Organisation', meta: { width: '32%' }, cell: (c) => <OrgLink id={c.row.original.id} name={c.getValue()} /> }),
    col.accessor((r) => typeLabel(r.type), { id: 'type', header: 'Type', meta: { width: '20%' } }),
    col.accessor((r) => r.district ?? r.town ?? '–', { id: 'district', header: 'District', meta: { width: '18%' } }),
    col.accessor((r) => r.contact ?? '–', { id: 'contact', header: 'Point of contact', meta: { width: '18%' } }),
    col.accessor('onboarded', { header: 'Onboarded', meta: { width: '12%', nowrap: true }, cell: (c) => formatDate(c.getValue()) }),
  ], []);

  return (
    <Page>
      <PageHeader title="Organizations" description="Businesses and institutions on SMEDS: retailers, co-operatives, suppliers, banks, buyers and scheme operators" beside={<AppViews />} />
      {s.isError && <Text c="red">Could not load the dashboard: {(s.error as Error).message}</Text>}

      <div style={{ flex: '0 0 auto', display: 'grid', gridTemplateColumns: 'repeat(auto-fit, minmax(170px, 1fr))', gap: 12 }}>
        <FigureTile label="Organisations" value={n(d?.organizations)} note={d ? `${n(d.onboardedThisYear)} onboarded this year` : undefined} to={`${base}/list`} />
        <FigureTile label="Active" value={n(d?.active)} to={`${base}/list?status=active`} />
        <FigureTile label="Locations" value={n(d?.locations)} note="offices, outlets and depots" />
        <FigureTile label="Affiliated beneficiaries" value={n(d?.affiliatedFarmers)} note="members of an organisation" />
      </div>

      <div style={{ flex: '0 0 auto', display: 'grid', gridTemplateColumns: 'repeat(auto-fit, minmax(250px, 1fr))', gap: 12 }}>
        <ChartPanel title="Organisations by type">
          <BarList bars={d?.byType.map((t) => ({ label: typeLabel(t.key), count: t.count, to: `${base}/list?type=${t.key}` }))} max={8} otherNoun="types" />
        </ChartPanel>
        <ChartPanel title="Organisations by district">
          <BarList bars={d?.byDistrict.map((t) => ({ label: t.key, count: t.count, to: t.key === 'Not recorded' ? undefined : `${base}/list?district=${encodeURIComponent(t.key)}` }))} max={8} otherNoun="districts" />
        </ChartPanel>
        <ChartPanel title="Onboarded by month">
          <MonthBars months={12} format={compact} empty="No organisations onboarded in the last 12 months."
                     points={d?.onboardedByMonth.map((m) => ({ month: m.key, value: m.count }))} />
        </ChartPanel>
      </div>

      <DataTable label="Recently onboarded" data={d?.recent ?? []} columns={columns} getRowId={(r) => String(r.id)} isActive={(r) => r.active}
                 loading={s.isLoading} footer="10 most recently onboarded organisations" />
    </Page>
  );
}
