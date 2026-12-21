import { createContext, useContext } from 'react';

/** Set by Suppliers (Input Supply) and Off-Takers (Commodity Trading): the Organizations list locked to one type. */
export interface OrgPreset {
  type: string;
  title: string;
  description: string;
}

export const OrgPresetContext = createContext<OrgPreset | null>(null);
export const useOrgPreset = () => useContext(OrgPresetContext);
