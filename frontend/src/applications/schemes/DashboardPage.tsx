import { Text } from '@mantine/core';
import { createColumnHelper } from '@tanstack/react-table';
import { useMemo } from 'react';
import { BarList, ChartPanel, compact, MonthBars } from '@/components/Charts';
import { DataTable } from '@/components/DataTable';
import { FigureTile } from '@/components/FigureTile';
import { Page, PageHeader } from '@/components/Page';
import { formatMoneyShort } from '@/lib/format';
import { useSummary, type SchemeRow } from './api';
import { AppViews, KindChips, SchemeLink, useBase } from './shared';

const col = createColumnHelper<SchemeRow>();
const n = (v: number | undefined) => (v === undefined ? '…' : v.toLocaleString('en-GB'));

/** Schemes › Dashboard. Figures and bars open the list behind them. */
export function DashboardPage() {
  const base = useBase();
  const s = useSummary();
  const d = s.data;

  const columns = useMemo(() => [
    col.accessor('name', { header: 'Scheme', meta: { width: '28%' }, cell: (c) => <SchemeLink id={c.row.original.id} name={c.getValue()} /> }),
    col.accessor((r) => r.owner ?? '–', { id: 'owner', header: 'Owner', meta: { width: '24%' } }),
    col.accessor('kinds', { header: 'Kind', meta: { width: '24%' }, cell: (c) => <KindChips kinds={c.getValue()} /> }),
    col.accessor('farmers', { header: 'Beneficiaries', meta: { width: '12%', align: 'right' }, cell: (c) => c.getValue().toLocaleString('en-GB') }),
  ], []);

  return (
    <Page>
      <PageHeader title="Schemes" description="Programmes that enrol beneficiaries for inputs, credit or produce purchases" beside={<AppViews />} />
      {s.isError && <Text c="red">Could not load the dashboard: {(s.error as Error).message}</Text>}

      <div style={{ flex: '0 0 auto', display: 'grid', gridTemplateColumns: 'repeat(auto-fit, minmax(170px, 1fr))', gap: 12 }}>
        <FigureTile label="Schemes" value={n(d?.schemes)} note={d ? `${n(d.active)} active` : undefined} to={`${base}/list`} />
        <FigureTile label="Beneficiaries enrolled" value={n(d?.farmersEnrolled)} note="on at least one scheme" />
        <FigureTile label="Enrolments this year" value={n(d?.enrolmentsThisYear)} />
        <FigureTile label="Scheme capital" value={d ? formatMoneyShort(d.capital) : '…'} note="total across schemes" />
      </div>

      <div style={{ flex: '0 0 auto', display: 'grid', gridTemplateColumns: 'repeat(auto-fit, minmax(250px, 1fr))', gap: 12 }}>
        <ChartPanel title="Schemes by kind">
          <BarList bars={d?.byKind.map((k) => ({ label: k.label, count: k.count, to: `${base}/list?kind=${k.key}` }))} max={5} />
        </ChartPanel>
        <ChartPanel title="Schemes by owner">
          <BarList bars={d?.byOwner.map((o) => ({ label: o.label, count: o.count, to: o.key ? `${base}/list?owner=${o.key}` : undefined }))} max={7} otherNoun="owners" />
        </ChartPanel>
        <ChartPanel title="Beneficiary enrolments by month">
          <MonthBars months={12} format={compact} empty="No enrolments in the last 12 months."
                     points={d?.enrolmentsByMonth.map((m) => ({ month: m.month, value: m.count }))} />
        </ChartPanel>
      </div>

      <DataTable label="Largest schemes" isActive={(r) => r.active} data={d?.largest ?? []} columns={columns} getRowId={(r) => String(r.id)}
                 loading={s.isLoading} footer="10 schemes with the most beneficiaries" />
    </Page>
  );
}
