import {
  flexRender,
  getCoreRowModel,
  getSortedRowModel,
  useReactTable,
  type ColumnDef,
  type SortingState,
} from '@tanstack/react-table';
import { IconArrowDown, IconArrowUp } from '@tabler/icons-react';
import { useState, type ReactNode } from 'react';
import classes from './ui.module.css';

export interface ColumnMeta {
  align?: 'right';
  mono?: boolean;
  /** Width as a share of the table, e.g. '30%'. */
  width?: string;
  /** Keep the cell on one line (dates, codes, amounts). */
  nowrap?: boolean;
}

interface Props<T> {
  data: T[];
  columns: ColumnDef<T, any>[];
  getRowId: (row: T) => string;
  onRowClick?: (row: T) => void;
  selectedId?: string;
  /** Left side of the footer, e.g. "Rows 1–50 of 214". */
  footer?: ReactNode;
  /** Right side of the footer, e.g. paging. */
  footerRight?: ReactNode;
  emptyMessage?: ReactNode;
  loading?: boolean;
  label: string;
  /**
   * Active / inactive marker, as in the legacy console: a green square for active, red for inactive,
   * in a narrow first column. The words "Active" / "Inactive" go to screen readers and the tooltip.
   */
  isActive?: (row: T) => boolean;
}

/**
 * The shared table: scrolls inside its own frame with the column headings fixed, so the page never scrolls.
 * Place it as the last child of a Page (or any flex column) and it takes the remaining height.
 */
export function DataTable<T>({ data, columns, getRowId, onRowClick, selectedId, footer, footerRight, emptyMessage, loading, label, isActive }: Props<T>) {
  const [sorting, setSorting] = useState<SortingState>([]);
  const table = useReactTable({
    data,
    columns,
    state: { sorting },
    onSortingChange: setSorting,
    getRowId,
    getCoreRowModel: getCoreRowModel(),
    getSortedRowModel: getSortedRowModel(),
  });

  return (
    <section className={classes.tableFrame} aria-label={label} aria-busy={loading}>
      <div className={classes.tableScroll}>
        <table className={classes.table}>
          <thead>
            {table.getHeaderGroups().map((hg) => (
              <tr key={hg.id}>
                {isActive && <th scope="col" className={classes.markerCell}><span className={classes.visuallyHidden}>Status</span></th>}
                {hg.headers.map((h) => {
                  const meta = h.column.columnDef.meta as ColumnMeta | undefined;
                  const sorted = h.column.getIsSorted();
                  return (
                    <th key={h.id} scope="col" className={meta?.align === 'right' ? classes.right : undefined}
                        style={meta?.width ? { width: meta.width } : undefined}
                        aria-sort={sorted === 'asc' ? 'ascending' : sorted === 'desc' ? 'descending' : undefined}>
                      {h.isPlaceholder ? null : h.column.getCanSort() ? (
                        <button type="button" className={classes.sortButton} onClick={h.column.getToggleSortingHandler()}>
                          {flexRender(h.column.columnDef.header, h.getContext())}
                          {sorted === 'asc' && <IconArrowUp size={12} aria-hidden />}
                          {sorted === 'desc' && <IconArrowDown size={12} aria-hidden />}
                        </button>
                      ) : (
                        flexRender(h.column.columnDef.header, h.getContext())
                      )}
                    </th>
                  );
                })}
              </tr>
            ))}
          </thead>
          <tbody>
            {table.getRowModel().rows.map((row) => (
              <tr key={row.id}
                  className={[onRowClick ? classes.clickable : '', row.id === selectedId ? classes.selected : ''].join(' ').trim() || undefined}
                  onClick={onRowClick ? () => onRowClick(row.original) : undefined}
                  aria-selected={onRowClick ? row.id === selectedId : undefined}>
                {isActive && (() => {
                  const on = isActive(row.original);
                  const word = on ? 'Active' : 'Inactive';
                  return (
                    <td className={classes.markerCell} title={word}>
                      <span className={on ? classes.markerOn : classes.markerOff} aria-hidden />
                      <span className={classes.visuallyHidden}>{word}</span>
                    </td>
                  );
                })()}
                {row.getVisibleCells().map((cell) => {
                  const meta = cell.column.columnDef.meta as ColumnMeta | undefined;
                  const cls = [meta?.align === 'right' ? classes.right : '', meta?.mono ? classes.mono : ''].join(' ').trim();
                  return <td key={cell.id} className={cls || undefined} style={meta?.nowrap ? { whiteSpace: 'nowrap' } : undefined}>{flexRender(cell.column.columnDef.cell, cell.getContext())}</td>;
                })}
              </tr>
            ))}
          </tbody>
        </table>
        {!loading && data.length === 0 && <div className={classes.empty}>{emptyMessage ?? 'Nothing to show.'}</div>}
        {loading && <div className={classes.empty}>Loading…</div>}
      </div>
      {(footer || footerRight) && (
        <div className={classes.tableFooter}><span>{footer}</span><span>{footerRight}</span></div>
      )}
    </section>
  );
}
