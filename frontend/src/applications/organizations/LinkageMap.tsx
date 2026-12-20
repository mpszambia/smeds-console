import {
  BaseEdge, Background, Controls, EdgeLabelRenderer, getBezierPath, Handle, MarkerType, Position, ReactFlow,
  type Edge, type EdgeProps, type Node, type NodeProps,
} from '@xyflow/react';
import '@xyflow/react/dist/style.css';
import { useMemo } from 'react';
import { Link, useNavigate } from 'react-router-dom';
import { typeLabel as contractTypeLabel } from '@/applications/contracts/api';
import { typeLabel, type Linkage } from './api';

/** How many partners to draw on each side; the rest are summed into one "more" node (the table lists them all). */
const MAX_PER_SIDE = 7;
/** Gap between columns: wide enough for an arrow and its contract-number label. */
const COL_GAP = 380;
const ROW_H = 68;

interface Partner {
  id: number;
  name: string;
  type?: string;
  contracts: number;
  current: number;
  contractTypes: string[];
  refs: { id: number; number: string; current: boolean }[];
}

type OrgNodeData = { name: string; subtitle: string; centre?: boolean; more?: boolean; side: 'left' | 'right' | 'centre' };

/** An organisation box. Handles: partners on the left send from their right edge; clients receive on their left edge. */
function OrgNode({ data }: NodeProps<Node<OrgNodeData>>) {
  const style: React.CSSProperties = data.centre
    ? { background: '#0B2530', color: '#fff', border: '1px solid #0B2530' }
    : data.more
      ? { background: '#F4F7F9', color: '#5B6770', border: '1px dashed #B8C4CB' }
      : { background: '#fff', color: '#1F2933', border: '1px solid #D5DCE0', cursor: 'pointer' };
  return (
    <div style={{ ...style, borderRadius: 8, padding: '7px 12px', width: 230, fontSize: 12.5, lineHeight: 1.35 }}>
      {data.side !== 'left' && <Handle type="target" position={Position.Left} style={{ opacity: 0 }} />}
      <div style={{ fontWeight: 600, whiteSpace: 'nowrap', overflow: 'hidden', textOverflow: 'ellipsis' }} title={data.name}>{data.name}</div>
      <div style={{ fontSize: 11.5, opacity: 0.75, whiteSpace: 'nowrap', overflow: 'hidden', textOverflow: 'ellipsis' }}>{data.subtitle}</div>
      {data.side !== 'right' && <Handle type="source" position={Position.Right} style={{ opacity: 0 }} />}
    </div>
  );
}
const nodeTypes = { org: OrgNode };

type ContractEdgeData = { refs: Partner['refs']; total: number; partnerSide: 'left' | 'right'; contractsPath?: string };

/**
 * A linkage arrow labelled with its newest contract number and "+N" for the rest (hover lists the newest three). The label sits near
 * the partner's end so labels don't pile up where the arrows meet; each number opens its contract.
 */
function ContractEdge({ id, sourceX, sourceY, targetX, targetY, sourcePosition, targetPosition, style, markerEnd, data }: EdgeProps<Edge<ContractEdgeData>>) {
  const [path] = getBezierPath({ sourceX, sourceY, targetX, targetY, sourcePosition, targetPosition });
  const t = data?.partnerSide === 'left' ? 0.3 : 0.7;
  const x = sourceX + (targetX - sourceX) * t;
  const y = sourceY + (targetY - sourceY) * (data?.partnerSide === 'left' ? 0.12 : 0.88);
  const more = (data?.total ?? 0) - 1;
  return (
    <>
      <BaseEdge id={id} path={path} style={style} markerEnd={markerEnd} />
      {data && data.refs.length > 0 && (
        <EdgeLabelRenderer>
          <div className="nodrag nopan" title={data.refs.map((r) => r.number).join(', ') + (data.total > data.refs.length ? ` and ${data.total - data.refs.length} more` : '')} style={{
            position: 'absolute', transform: `translate(-50%, -50%) translate(${x}px, ${y}px)`, pointerEvents: 'all',
            background: '#fff', border: '1px solid #DDE2E5', borderRadius: 6, padding: '1px 6px', fontSize: 10.5, lineHeight: 1.5,
            fontVariantNumeric: 'tabular-nums', whiteSpace: 'nowrap', boxShadow: '0 1px 2px rgba(0,0,0,0.04)',
          }}>
            {(() => {
              const r = data.refs[0];
              const colour = r.current ? '#1F5F8B' : '#7A8790';
              return data.contractsPath
                ? <Link to={`${data.contractsPath}/${r.id}`} style={{ color: colour, textDecoration: 'none', fontWeight: 600 }}>{r.number}</Link>
                : <span style={{ color: colour, fontWeight: 600 }}>{r.number}</span>;
            })()}
            {more > 0 && <span style={{ color: '#7A8790' }}> +{more.toLocaleString('en-GB')}</span>}
          </div>
        </EdgeLabelRenderer>
      )}
    </>
  );
}
const edgeTypes = { contract: ContractEdge };

function partnersOf(linkages: Linkage[], direction: Linkage['direction']): Partner[] {
  const byId = new Map<number, Partner>();
  for (const l of linkages.filter((x) => x.direction === direction)) {
    const p = byId.get(l.partnerId) ?? { id: l.partnerId, name: l.partner, type: l.partnerType, contracts: 0, current: 0, contractTypes: [], refs: [] };
    p.refs.push(...(l.latestContracts ?? []));
    p.contracts += l.contracts;
    p.current += l.current;
    if (!p.contractTypes.includes(l.contractType)) p.contractTypes.push(l.contractType);
    byId.set(l.partnerId, p);
  }
  for (const p of byId.values()) p.refs = p.refs.slice(0, 3);
  return [...byId.values()].sort((a, b) => b.contracts - a.contracts || a.name.localeCompare(b.name));
}

const plural = (n: number, word: string) => `${n.toLocaleString('en-GB')} ${word}${n === 1 ? '' : 's'}`;

/**
 * The organisation's place in the value chain, from its contracts: contractors that supply it on the left,
 * flowing in; clients it supplies on the right. Arrow thickness grows with the number of contracts;
 * arrows with current (not completed) contracts are animated. Click a partner to open it.
 */
export function LinkageMap({ org, linkages, basePath, contractsPath }:
  { org: { id: number; name: string; type?: string }; linkages: Linkage[]; basePath: string; contractsPath?: string }) {
  const navigate = useNavigate();

  const { nodes, edges } = useMemo(() => {
    const suppliers = partnersOf(linkages, 'FROM_CONTRACTOR');
    const clients = partnersOf(linkages, 'TO_CLIENT');
    // Only the sides the organisation has: no empty half when it has only suppliers or only clients.
    const COL_X = { left: 0, centre: suppliers.length ? COL_GAP : 0, right: (suppliers.length ? COL_GAP : 0) + COL_GAP };
    const nodes: Node<OrgNodeData>[] = [];
    const edges: Edge[] = [];
    const rows = Math.max(Math.min(suppliers.length, MAX_PER_SIDE + 1), Math.min(clients.length, MAX_PER_SIDE + 1), 1);
    const centreY = ((rows - 1) * ROW_H) / 2;
    nodes.push({ id: 'org', type: 'org', position: { x: COL_X.centre, y: centreY }, data: { name: org.name, subtitle: typeLabel(org.type), centre: true, side: 'centre' } });

    const place = (list: Partner[], side: 'left' | 'right') => {
      const shown = list.slice(0, MAX_PER_SIDE);
      const rest = list.slice(MAX_PER_SIDE);
      const count = shown.length + (rest.length ? 1 : 0);
      const top = centreY - ((count - 1) * ROW_H) / 2;
      shown.forEach((p, i) => {
        const id = `${side}-${p.id}`;
        nodes.push({
          id, type: 'org', position: { x: side === 'left' ? COL_X.left : COL_X.right, y: top + i * ROW_H },
          data: { name: p.name, subtitle: `${contractTypeLabel(p.contractTypes[0])}${p.contractTypes.length > 1 ? ` +${p.contractTypes.length - 1}` : ''} · ${plural(p.contracts, 'contract')}`, side },
        });
        const width = 1.25 + Math.min(4, Math.log2(p.contracts + 1));
        const colour = p.current > 0 ? '#1F5F8B' : '#9FB3BD';
        edges.push({
          id: `e-${id}`,
          type: 'contract',
          data: { refs: p.refs, total: p.contracts, partnerSide: side, contractsPath },
          source: side === 'left' ? id : 'org',
          target: side === 'left' ? 'org' : id,
          animated: p.current > 0,
          style: { stroke: colour, strokeWidth: width },
          // Marker size scales with the line width; divide it out so every arrowhead looks the same.
          markerEnd: { type: MarkerType.ArrowClosed, color: colour, width: 22 / width, height: 22 / width },
        });
      });
      if (rest.length) {
        const id = `${side}-more`;
        const contracts = rest.reduce((n, p) => n + p.contracts, 0);
        nodes.push({
          id, type: 'org', position: { x: side === 'left' ? COL_X.left : COL_X.right, y: top + shown.length * ROW_H },
          data: { name: `${rest.length} more ${side === 'left' ? 'suppliers' : 'clients'}`, subtitle: `${plural(contracts, 'contract')} · listed below`, more: true, side },
        });
        edges.push({
          id: `e-${id}`, source: side === 'left' ? id : 'org', target: side === 'left' ? 'org' : id,
          style: { stroke: '#C9D3D9', strokeDasharray: '4 4' }, markerEnd: { type: MarkerType.ArrowClosed, color: '#C9D3D9' },
        });
      }
    };
    place(suppliers, 'left');
    place(clients, 'right');
    return { nodes, edges };
  }, [linkages, org, contractsPath]);

  return (
    <div style={{ height: '100%', width: '100%' }} aria-label={`Linkages of ${org.name}: suppliers on the left, clients on the right`}>
      <ReactFlow
        nodes={nodes} edges={edges} nodeTypes={nodeTypes} edgeTypes={edgeTypes} fitView fitViewOptions={{ padding: 0.08 }}
        nodesDraggable={false} nodesConnectable={false} elementsSelectable={false} minZoom={0.3} maxZoom={1.5}
        onNodeClick={(_, n) => {
          const m = /^(left|right)-(\d+)$/.exec(n.id);
          if (m) navigate(`${basePath}/${m[2]}/linkages`);
        }}
        proOptions={{ hideAttribution: false }}
      >
        <Background gap={20} color="#EEF2F4" />
        <Controls showInteractive={false} position="bottom-right" />
      </ReactFlow>
    </div>
  );
}
