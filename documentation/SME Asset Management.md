# SME Asset Management

## How to Add Assets to a Farmer

### Through the Production Assets Module

**Navigation:** `Administration → Production Assets`

**Steps:**

1. Navigate to **Administration → Production Assets** in the main menu

2. Click on an **Asset Type** (e.g., "Cattle", "Land", etc.) from the left panel

3. The system displays all farmers registered with that asset type

4. Select the **farmer** from the farmers list

5. The system will show the farmer's existing assets in the middle panel

6. To add a new asset, use the **"Edit"** button in the toolbar

7. In the edit form, you can modify:
   - **Asset Reference** (unique identifier for the asset)
   - **Units** (quantity of the asset)
   - Other asset attributes

8. Click **"Save"** to register the changes

## Viewing Farmer Assets

Farmer assets can be viewed in two locations:

### 1. Production Assets Module
**Navigation:** `Administration → Production Assets`
- View assets grouped by asset type
- See all farmers with specific asset types
- Access asset dashboards and yield tracking

### 2. Farmer Profile Assets Tab
**Navigation:** `Administration → Farmers → Farmer Register → [Select Farmer] → Assets Tab`
- View all assets for a specific farmer
- Displays: Asset Type, Asset Reference, Units, Location, Registration Date
- Integrated into the farmer's profile for quick access

## Asset Data Structure

Assets are stored in the `production_assets` table with the following key fields:

| Field | Description |
|-------|-------------|
| `farmerId` | The beneficiary ID of the farmer (from `beneficiaries` table) |
| `assetTypeId` | The type of asset (from `production_asset_types` table) |
| `assetReference` | A unique reference identifier for the asset |
| `units` | Number of units of the asset |
| `locationId` | The cooperative/location where the asset is registered |
| `creationTime` | Registration timestamp |

## Asset Types

Asset types are managed in the `production_asset_types` table. Common asset types include:
- Cattle
- Land
- Equipment
- Livestock
- Other agricultural production assets

To add new asset types, use the **"Add"** button in the Production Assets module toolbar.
