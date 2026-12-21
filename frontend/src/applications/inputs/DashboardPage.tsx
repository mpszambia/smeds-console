import { Text } from '@mantine/core';
import { createColumnHelper } from '@tanstack/react-table';
import { useMemo } from 'react';
import { BarList, ChartPanel, MonthBars } from '@/components/Charts';
import { DataTable } from '@/components/DataTable';
import { FigureTile } from '@/components/FigureTile';
import { Page, PageHeader } from '@/components/Page';
import { formatDate, formatMoney, formatMoneyShort } from '@/lib/format';
import { useSummary, type InputRow } from './api';
import { AppViews, InputLink, quantity, useBase } from './shared';

const col = createColumnHelper<InputRow>();
const n = (v: number | undefined) => (v === undefined ? '…' : v.toLocaleString('en-GB'));

/** Inputs › Dashboard. Figures and bars open the list or record behind them. */
export function DashboardPage() {
  const base = useBase();
  const s = useSummary();
  const d = s.data;

  const columns = useMemo(() => [
    col.accessor('name', { header: 'Input', meta: { width: '26%' }, cell: (c) => <InputLink id={c.row.original.id} name={c.getValue()} /> }),
    col.accessor((r) => r.supplier ?? '–', { id: 'supplier', header: 'Supplier', meta: { width: '22%' } }),
    col.accessor('valueSold', { header: 'Sold (K)', meta: { width: '15%', align: 'right', mono: true }, cell: (c) => formatMoney(c.getValue(), false) }),
    col.accessor((r) => quantity(r.quantitySold, r.uom), { id: 'qty', header: 'Quantity', meta: { width: '13%', align: 'right', mono: true, nowrap: true } }),
    col.accessor('sales', { header: 'Sales', meta: { width: '9%', align: 'right' }, cell: (c) => c.getValue().toLocaleString('en-GB') }),
    col.accessor('lastSale', { header: 'Last sale', meta: { width: '15%', nowrap: true }, cell: (c) => formatDate(c.getValue()) }),
  ], []);

  return (
    <Page>
      <PageHeader title="Inputs" description="Seed, fertiliser and other products: suppliers, distributors, stock held and sales to beneficiaries" beside={<AppViews />} />
      {s.isError && <Text c="red">Could not load the dashboard: {(s.error as Error).message}</Text>}

      <div style={{ flex: '0 0 auto', display: 'grid', gridTemplateColumns: 'repeat(auto-fit, minmax(128px, 1fr))', gap: 12 }}>
        <FigureTile label="Inputs" value={n(d?.inputs)} note={d ? `${n(d.active)} active · ${n(d.types)} types` : undefined} to={`${base}/list`} />
        <FigureTile label="Suppliers" value={n(d?.suppliers)} note={d ? `${n(d.distributors)} distributor${d.distributors === 1 ? '' : 's'}` : undefined} />
        <FigureTile label="Sold to beneficiaries" value={d ? formatMoneyShort(d.valueSold) : '…'} note={d ? `${n(d.sales)} sales` : undefined} mono
                    to={`${base}/list?trading=sold&sort=sold`} />
        <FigureTile label="Sold this year" value={d ? formatMoneyShort(d.valueThisYear) : '…'} mono />
        <FigureTile label="Beneficiaries buying" value={n(d?.farmersBuying)} note="bought at least once" />
      </div>

      <div style={{ flex: '0 0 auto', display: 'grid', gridTemplateColumns: 'repeat(auto-fit, minmax(250px, 1fr))', gap: 12 }}>
        <ChartPanel title="Sales by input">
          <BarList bars={d?.byInput.map((c) => ({ label: c.label, count: c.value, to: c.key ? `${base}/${c.key}` : undefined }))}
                   max={7} otherNoun="inputs" format={formatMoneyShort} empty="No inputs sold yet." />
        </ChartPanel>
        <ChartPanel title="Sales by type">
          <BarList bars={d?.byType.map((t) => ({ label: t.label, count: t.value, to: t.key ? `${base}/list?type=${t.key}&trading=sold&sort=sold` : undefined }))}
                   max={7} otherNoun="types" format={formatMoneyShort} empty="No inputs sold yet." />
        </ChartPanel>
        <ChartPanel title="Sales by supplier">
          <BarList bars={d?.bySupplier.map((t) => ({ label: t.label, count: t.value, to: t.key ? `${base}/list?supplier=${t.key}&trading=sold&sort=sold` : undefined }))}
                   max={7} otherNoun="suppliers" format={formatMoneyShort} empty="No inputs sold yet." />
        </ChartPanel>
        <ChartPanel title="Sales by month">
          <MonthBars months={12} format={formatMoneyShort} empty="No inputs sold in the last 12 months."
                     points={d?.soldByMonth.map((m) => ({ month: m.month, value: m.value }))} />
        </ChartPanel>
      </div>

      <DataTable label="Best selling" isActive={(r) => r.active} data={d?.bestSelling ?? []} columns={columns} getRowId={(r) => String(r.id)}
                 loading={s.isLoading} footer="10 inputs with the highest sales value" emptyMessage="No inputs sold yet." />
    </Page>
  );
}
