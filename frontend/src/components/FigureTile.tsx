import { Link } from 'react-router-dom';
import classes from './ui.module.css';

interface Props {
  label: string;
  value: string;
  note?: string;
  /** Where the figure comes from: the list behind it. */
  to?: string;
  mono?: boolean;
}

export function FigureTile({ label, value, note, to, mono }: Props) {
  const body = (
    <>
      <span className={classes.tileLabel}>{label}</span>
      <span className={`${classes.tileValue} ${mono ? classes.mono : ''}`}>{value}</span>
      {note && <span className={classes.tileNote}>{note}</span>}
    </>
  );
  return to ? <Link to={to} className={classes.tile}>{body}</Link> : <div className={classes.tile}>{body}</div>;
}
