import { Text } from '@mantine/core';
import { createColumnHelper } from '@tanstack/react-table';
import { useMemo } from 'react';
import { BarList, ChartPanel } from '@/components/Charts';
import { DataTable } from '@/components/DataTable';
import { FigureTile } from '@/components/FigureTile';
import { Page, PageHeader } from '@/components/Page';
import { formatDate, formatMoneyShort, humanize } from '@/lib/format';
import { typeLabel, useSummary, type ContractRow } from './api';
import { AppViews, ContractLink, ContractStatusChip, useBase } from './shared';

const col = createColumnHelper<ContractRow>();
const n = (v: number | undefined) => (v === undefined ? '…' : v.toLocaleString('en-GB'));

/** Contracts › Dashboard. Figures and bars open the list behind them. */
export function DashboardPage() {
  const base = useBase();
  const s = useSummary();
  const d = s.data;

  const columns = useMemo(() => [
    col.accessor('number', { header: 'Contract', meta: { width: '16%', nowrap: true }, cell: (c) => <ContractLink id={c.row.original.id} number={c.getValue()} /> }),
    col.accessor((r) => typeLabel(r.type), { id: 'type', header: 'Type', meta: { width: '18%' } }),
    col.accessor((r) => r.client ?? '–', { id: 'client', header: 'Client', meta: { width: '22%' } }),
    col.accessor((r) => r.contractor ?? '–', { id: 'contractor', header: 'Contractor', meta: { width: '22%' } }),
    col.accessor('effective', { header: 'Effective', meta: { width: '11%', nowrap: true }, cell: (c) => formatDate(c.getValue()) }),
    col.accessor('status', { header: 'Status', meta: { width: '11%' }, cell: (c) => <ContractStatusChip status={c.getValue()} /> }),
  ], []);

  return (
    <Page>
      <PageHeader title="Contracts" description="Agreements between organisations to supply inputs, buy produce or provide services" beside={<AppViews />} />
      {s.isError && <Text c="red">Could not load the dashboard: {(s.error as Error).message}</Text>}

      <div style={{ flex: '0 0 auto', display: 'grid', gridTemplateColumns: 'repeat(auto-fit, minmax(170px, 1fr))', gap: 12 }}>
        <FigureTile label="Current contracts" value={n(d?.current)} note={d ? `${n(d.contracts)} in all` : undefined} to={`${base}/list`} />
        <FigureTile label="Registered" value={n(d ? (d.byStatus.find((x) => x.key === 'REGISTERED')?.count ?? 0) : undefined)} note="not yet activated" to={`${base}/list?status=REGISTERED`} />
        <FigureTile label="Completed" value={n(d?.completed)} to={`${base}/list?view=completed`} />
        <FigureTile label="Value of current contracts" value={d ? formatMoneyShort(d.currentValue) : '…'} note="agreed volume × unit price" />
      </div>

      <div style={{ flex: '0 0 auto', display: 'grid', gridTemplateColumns: 'repeat(auto-fit, minmax(250px, 1fr))', gap: 12 }}>
        <ChartPanel title="Current contracts by type">
          <BarList bars={d?.byType.map((t) => ({ label: typeLabel(t.key), count: t.count, to: `${base}/list?type=${t.key}` }))} max={7} otherNoun="types" />
        </ChartPanel>
        <ChartPanel title="All contracts by status">
          <BarList bars={d?.byStatus.map((t) => ({
            label: humanize(t.key), count: t.count,
            to: t.key === 'COMPLETE' ? `${base}/list?view=completed` : `${base}/list?view=all&status=${t.key}`,
          }))} max={5} />
        </ChartPanel>
        <ChartPanel title="Current contracts by client">
          <BarList bars={d?.byClient.map((t) => ({ label: t.key, count: t.count, to: `${base}/list?q=${encodeURIComponent(t.key)}` }))} max={7} otherNoun="clients" />
        </ChartPanel>
      </div>

      <DataTable label="Latest contracts" data={d?.recent ?? []} columns={columns} getRowId={(r) => String(r.id)} isActive={(r) => r.active}
                 loading={s.isLoading} footer="10 contracts with the latest effective dates" />
    </Page>
  );
}
