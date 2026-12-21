import { Text } from '@mantine/core';
import { createColumnHelper } from '@tanstack/react-table';
import { useMemo } from 'react';
import { useParams } from 'react-router-dom';
import { BarList, ChartPanel, MonthBars } from '@/components/Charts';
import { DataTable } from '@/components/DataTable';
import { FigureTile } from '@/components/FigureTile';
import { Page, PageHeader } from '@/components/Page';
import { formatDate, formatMoney, formatMoneyShort } from '@/lib/format';
import { useAppPath } from '@/shell/appLinks';
import { useSummary, type CommodityRow } from './api';
import { AppViews, CommodityLink, priceRange, quantity, useBase } from './shared';

const col = createColumnHelper<CommodityRow>();
const n = (v: number | undefined) => (v === undefined ? '…' : v.toLocaleString('en-GB'));

/** Commodities › Dashboard. Figures and bars open the list or record behind them. */
export function DashboardPage() {
  const base = useBase();
  const organizations = useAppPath('organizations', useParams().module);
  const s = useSummary();
  const d = s.data;

  const columns = useMemo(() => [
    col.accessor('name', { header: 'Commodity', meta: { width: '24%' }, cell: (c) => <CommodityLink id={c.row.original.id} name={c.getValue()} /> }),
    col.accessor('valueBought', { header: 'Bought (K)', meta: { width: '16%', align: 'right', mono: true }, cell: (c) => formatMoney(c.getValue(), false) }),
    col.accessor((r) => quantity(r.quantityBought, r.uom), { id: 'qty', header: 'Quantity', meta: { width: '17%', align: 'right', mono: true, nowrap: true } }),
    col.accessor('purchases', { header: 'Purchases', meta: { width: '11%', align: 'right' }, cell: (c) => c.getValue().toLocaleString('en-GB') }),
    col.accessor((r) => priceRange(r.minPrice, r.maxPrice), { id: 'price', header: 'Catalogue price', meta: { width: '17%', align: 'right', mono: true, nowrap: true } }),
    col.accessor('lastPurchase', { header: 'Last purchase', meta: { width: '15%', nowrap: true }, cell: (c) => formatDate(c.getValue()) }),
  ], []);

  return (
    <Page>
      <PageHeader title="Commodities" description="Produce traded on the platform: who lists it, stock held and what is bought from beneficiaries" beside={<AppViews />} />
      {s.isError && <Text c="red">Could not load the dashboard: {(s.error as Error).message}</Text>}

      <div style={{ flex: '0 0 auto', display: 'grid', gridTemplateColumns: 'repeat(auto-fit, minmax(128px, 1fr))', gap: 12 }}>
        <FigureTile label="Commodities" value={n(d?.commodities)} note={d ? `${n(d.active)} active` : undefined} to={`${base}/list`} />
        <FigureTile label="Traders" value={n(d?.traders)} note={d ? `${n(d.listings)} catalogue listings` : undefined} />
        <FigureTile label="Produce bought" value={d ? formatMoneyShort(d.valueBought) : '…'} note={d ? `${n(d.purchases)} purchases` : undefined} mono
                    to={`${base}/list?trading=bought&sort=bought`} />
        <FigureTile label="Bought this year" value={d ? formatMoneyShort(d.valueThisYear) : '…'} mono />
        <FigureTile label="Beneficiaries selling" value={n(d?.farmersSelling)} note="sold produce at least once" />
      </div>

      <div style={{ flex: '0 0 auto', display: 'grid', gridTemplateColumns: 'repeat(auto-fit, minmax(250px, 1fr))', gap: 12 }}>
        <ChartPanel title="Produce bought by commodity">
          <BarList bars={d?.byCommodity.map((c) => ({ label: c.label, count: c.value, to: c.key ? `${base}/${c.key}` : undefined }))}
                   max={7} otherNoun="commodities" format={formatMoneyShort} empty="No produce bought yet." />
        </ChartPanel>
        <ChartPanel title="Produce bought by buyer">
          <BarList bars={d?.byBuyer.map((b) => ({ label: b.label, count: b.value, to: b.key && organizations ? `${organizations}/${b.key}` : undefined }))}
                   max={7} otherNoun="buyers" format={formatMoneyShort} empty="No produce bought yet." />
        </ChartPanel>
        <ChartPanel title="Produce bought by month">
          <MonthBars months={12} format={formatMoneyShort} empty="No produce bought in the last 12 months."
                     points={d?.boughtByMonth.map((m) => ({ month: m.month, value: m.value }))} />
        </ChartPanel>
      </div>

      <DataTable label="Most bought" isActive={(r) => r.active} data={d?.mostBought ?? []} columns={columns} getRowId={(r) => String(r.id)}
                 loading={s.isLoading} footer="10 commodities with the highest value bought" emptyMessage="No produce bought yet." />
    </Page>
  );
}
