<%@ taglib prefix="sql" uri="http://java.sun.com/jsp/jstl/sql" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="util" uri="mps-util" %>
<%@ page import="com.mps.transfers.domain.business.interfaces.FundsControllerInterface" %>
<%@ page import="com.mps.transfers.domain.model.enums.VaultTransactionType" %>
<%@ page import="com.mps.transfers.domain.model.views.TransferEODReconciliation" %>
<%@ page import="com.mps.transfers.domain.model.views.Vault" %>
<%@ page import="com.mps.transfers.security.web.views.User" %>
<%@ page import="com.mps.transfers.spring.SpringApplicationContext" %>
<%@ page import="java.sql.Timestamp" %>
<%@ page import="java.util.Date" %>
<%--
  Created by IntelliJ IDEA.
  User: marcus
  Date: Feb 1, 2010
  Time: 1:59:25 PM
  To change this template use File | Settings | File Templates.
--%>
<%
    User currentUser = (User) session.getAttribute(User.SessionAttributeName);
    TransferEODReconciliation ter;
    Date date = new Date();
    java.sql.Date eodDate = new java.sql.Date(date.getTime());
    boolean reconciles;

    try {

        FundsControllerInterface fundsController = (FundsControllerInterface) SpringApplicationContext.getApplicationContext().getBean("fundsController");

        /**
         * Ensure that nothing has been written to avoid duplicates
         */
        /*String constraints = " WHERE DATE(eod_date) = DATE(NOW()) AND locationId = " + currentUser.getLocationId();
        ArrayList<TransferEODReconciliation> recos = fundsController.getReconciliations(constraints, null);
        */
        Boolean isBranchClosed = fundsController.isBranchClosed(currentUser.getLocationId());
        if (!isBranchClosed) {

            Boolean processMobileRecon = Boolean.parseBoolean(request.getParameter("processMobileRecon"));

            /**
             * OpeningBalance
             */

            String expectedOpeningBalanceStr = request.getParameter("expectedOpeningBalance");
            String actualOpeningBalanceStr = request.getParameter("actualOpeningBalance");
            Double expectedOpeningBalance = Double.valueOf(expectedOpeningBalanceStr);
            Double actualOpeningBalance = Double.valueOf(actualOpeningBalanceStr);

            Double adjustmentAmount;
            adjustmentAmount = actualOpeningBalance - expectedOpeningBalance;
            if (adjustmentAmount == 0)
                reconciles = true;
            else
                reconciles = false;

            ter = new TransferEODReconciliation();
            ter.setCashOnHand(actualOpeningBalance);
            ter.setClassification(VaultTransactionType.OPENING_BALANCE.toString());
            ter.setEodTotal(expectedOpeningBalance);
            ter.setEodDate(eodDate);
            ter.setLocationId(currentUser.getLocationId());
            ter.setUserId(currentUser.getUserId());
            ter.setReconciles(reconciles);
            ter.setCreationTime(new Timestamp(System.currentTimeMillis()));

            fundsController.createReconciliation(ter);

            /**
             * In-Branch Opening Balance
             */

            String in_branchEOBStr = request.getParameter("in_branchEOB");
            String in_branchAOBStr = request.getParameter("in_branchAOB");
            Double in_branchEOB = Double.valueOf(in_branchEOBStr);
            Double in_branchAOB = Double.valueOf(in_branchAOBStr);

            adjustmentAmount = in_branchAOB - in_branchEOB;
            if (adjustmentAmount == 0)
                reconciles = true;
            else
                reconciles = false;

            ter = new TransferEODReconciliation();
            ter.setCashOnHand(in_branchAOB);
            ter.setClassification(VaultTransactionType.IN_BRANCH_OPENING_BALANCE.toString());
            ter.setEodTotal(in_branchEOB);
            ter.setEodDate(eodDate);
            ter.setLocationId(currentUser.getLocationId());
            ter.setUserId(currentUser.getUserId());
            ter.setReconciles(reconciles);
            ter.setCreationTime(new Timestamp(System.currentTimeMillis()));

            fundsController.createReconciliation(ter);

            /**
             * Transfers-In
             */

            String expectedTransfersInStr = request.getParameter("expectedTransfersIn");
            String actualTransfersInStr = request.getParameter("actualTransfersIn");
            Double expectedTransfersIn = Double.valueOf(expectedTransfersInStr);
            Double actualTransfersIn = Double.valueOf(actualTransfersInStr);

            adjustmentAmount = actualTransfersIn - expectedTransfersIn;
            if (adjustmentAmount == 0)
                reconciles = true;
            else
                reconciles = false;

            ter = new TransferEODReconciliation();
            ter.setCashOnHand(actualTransfersIn);
            ter.setClassification(VaultTransactionType.TRANSFER_IN.toString());
            ter.setEodTotal(expectedTransfersIn);
            ter.setEodDate(eodDate);
            ter.setLocationId(currentUser.getLocationId());
            ter.setUserId(currentUser.getUserId());
            ter.setReconciles(reconciles);
            ter.setCreationTime(new Timestamp(System.currentTimeMillis()));

            fundsController.createReconciliation(ter);

            /**
             * Cash-In
             */

            String expectedCashInStr = request.getParameter("expectedCashIn");
            String actualCashInStr = request.getParameter("actualCashIn");
            Double expectedCashIn = Double.valueOf(expectedCashInStr);
            Double actualCashIn = Double.valueOf(actualCashInStr);

            adjustmentAmount = actualCashIn - expectedCashIn;
            if (adjustmentAmount == 0) {
                reconciles = true;
            } else {
                reconciles = false;
            }

            ter = new TransferEODReconciliation();
            ter.setCashOnHand(actualCashIn);
            ter.setClassification(VaultTransactionType.CASH_IN.toString());
            ter.setEodTotal(expectedCashIn);
            ter.setEodDate(eodDate);
            ter.setLocationId(currentUser.getLocationId());
            ter.setUserId(currentUser.getUserId());
            ter.setReconciles(reconciles);
            ter.setCreationTime(new Timestamp(System.currentTimeMillis()));

            fundsController.createReconciliation(ter);

            /**
             * Cash-Out
             */

            String expectedCashOutStr = request.getParameter("expectedCashOut");
            String actualCashOutStr = request.getParameter("actualCashOut");
            Double expectedCashOut = Double.valueOf(expectedCashOutStr);
            Double actualCashOut = Double.valueOf(actualCashOutStr);

            adjustmentAmount = actualCashOut - expectedCashOut;
            if (adjustmentAmount == 0) {
                reconciles = true;
            } else {
                reconciles = false;
            }

            ter = new TransferEODReconciliation();
            ter.setCashOnHand(actualCashOut);
            ter.setClassification(VaultTransactionType.CASH_OUT.toString());
            ter.setEodTotal(expectedCashOut);
            ter.setEodDate(eodDate);
            ter.setLocationId(currentUser.getLocationId());
            ter.setUserId(currentUser.getUserId());
            ter.setReconciles(reconciles);
            ter.setCreationTime(new Timestamp(System.currentTimeMillis()));

            fundsController.createReconciliation(ter);

            /**
             * Transfers-Out
             */

            String expectedTransfersOutStr = request.getParameter("expectedTransfersOut");
            String actualTransfersOutStr = request.getParameter("actualTransfersOut");
            Double expectedTransfersOut = Double.valueOf(expectedTransfersOutStr);
            Double actualTransfersOut = Double.valueOf(actualTransfersOutStr);

            adjustmentAmount = actualTransfersOut - expectedTransfersOut;
            if (adjustmentAmount == 0)
                reconciles = true;
            else
                reconciles = false;

            ter = new TransferEODReconciliation();
            ter.setCashOnHand(actualTransfersOut);
            ter.setClassification(VaultTransactionType.TRANSFER_OUT.toString());
            ter.setEodTotal(expectedTransfersOut);
            ter.setEodDate(eodDate);
            ter.setLocationId(currentUser.getLocationId());
            ter.setUserId(currentUser.getUserId());
            ter.setReconciles(reconciles);
            ter.setCreationTime(new Timestamp(System.currentTimeMillis()));

            fundsController.createReconciliation(ter);

            /**
             * Reversals
             */

            String expectedReversalStr = request.getParameter("expectedReversal");
            String actualReversalsStr = request.getParameter("actualReversals");
            Double expectedReversal = Double.valueOf(expectedReversalStr);
            Double actualReversals = Double.valueOf(actualReversalsStr);

            adjustmentAmount = actualReversals - expectedReversal;
            if (adjustmentAmount == 0)
                reconciles = true;
            else
                reconciles = false;

            ter = new TransferEODReconciliation();
            ter.setCashOnHand(actualReversals);
            ter.setClassification(VaultTransactionType.REVERSALS.toString());
            ter.setEodTotal(expectedReversal);
            ter.setEodDate(eodDate);
            ter.setLocationId(currentUser.getLocationId());
            ter.setUserId(currentUser.getUserId());
            ter.setReconciles(reconciles);
            ter.setCreationTime(new Timestamp(System.currentTimeMillis()));

            fundsController.createReconciliation(ter);

            /**
             * Cancellations
             */

            String expectedCancellationsStr = request.getParameter("expectedCancellations");
            String actualCancellationsStr = request.getParameter("actualCancellations");
            Double expectedCancellations = Double.valueOf(expectedCancellationsStr);
            Double actualCancellations = Double.valueOf(actualCancellationsStr);

            adjustmentAmount = actualCancellations - expectedCancellations;
            if (adjustmentAmount == 0)
                reconciles = true;
            else
                reconciles = false;

            ter = new TransferEODReconciliation();
            ter.setCashOnHand(actualCancellations);
            ter.setClassification(VaultTransactionType.TRANSFER_ROLLBACK.toString());
            ter.setEodTotal(expectedCancellations);
            ter.setEodDate(eodDate);
            ter.setLocationId(currentUser.getLocationId());
            ter.setUserId(currentUser.getUserId());
            ter.setReconciles(reconciles);
            ter.setCreationTime(new Timestamp(System.currentTimeMillis()));

            fundsController.createReconciliation(ter);


            /**
             * Closing Balance
             */

            String in_branchECBStr = request.getParameter("in_branchECB");
            String in_branchACBStr = request.getParameter("in_branchACB");
            Double in_branchECB = Double.valueOf(in_branchECBStr);
            Double in_branchACB = Double.valueOf(in_branchACBStr);

            adjustmentAmount = in_branchACB - in_branchECB;
            if (adjustmentAmount == 0)
                reconciles = true;
            else
                reconciles = false;

            ter = new TransferEODReconciliation();
            ter.setCashOnHand(in_branchACB);
            ter.setClassification(VaultTransactionType.IN_BRANCH_CLOSING_BALANCE.toString());
            ter.setEodTotal(in_branchECB);
            ter.setEodDate(eodDate);
            ter.setLocationId(currentUser.getLocationId());
            ter.setUserId(currentUser.getUserId());
            ter.setReconciles(reconciles);
            ter.setCreationTime(new Timestamp(System.currentTimeMillis()));

            fundsController.createReconciliation(ter);

            if (processMobileRecon) {
                /**
                 * Mobile Opening Balance
                 */

                String mobileEOBStr = request.getParameter("mobileEOB");
                String mobileAOBStr = request.getParameter("mobileAOB");
                Double mobileEOB = Double.valueOf(mobileEOBStr);
                Double mobileAOB = Double.valueOf(mobileAOBStr);

                adjustmentAmount = mobileAOB - mobileEOB;
                if (adjustmentAmount == 0) {
                    reconciles = true;
                } else {
                    reconciles = false;
                }

                ter = new TransferEODReconciliation();
                ter.setCashOnHand(mobileAOB);
                ter.setClassification(VaultTransactionType.MOBILE_OPENING_BALANCE.toString());
                ter.setEodTotal(mobileEOB);
                ter.setEodDate(eodDate);
                ter.setLocationId(currentUser.getLocationId());
                ter.setUserId(currentUser.getUserId());
                ter.setReconciles(reconciles);
                ter.setCreationTime(new Timestamp(System.currentTimeMillis()));

                fundsController.createReconciliation(ter);

/**
 * Mobile Cash Injections
 */
                /*String mobileCashInjectionsStr = request.getParameter("mobileCashInjections");
                Double mobileCashInjections = Double.valueOf(mobileCashInjectionsStr);

                ter = new TransferEODReconciliation();
                ter.setCashOnHand(mobileCashInjections);
                ter.setClassification(VaultTransactionType.MOBILE_CASH_INJECTION.toString());
                ter.setEodTotal(mobileCashInjections);
                ter.setEodDate(eodDate);
                ter.setLocationId(currentUser.getLocationId());
                ter.setUserId(currentUser.getUserId());
                ter.setReconciles(true);
                ter.setCreationTime(new Timestamp(System.currentTimeMillis()));

                fundsController.createReconciliation(ter);*/

                /**
                 * Mobile Cash Receipt
                 */
                /*String mobileCashReceiptStr = request.getParameter("mobileCashReceipt");
                Double mobileCashReceipt = Double.valueOf(mobileCashReceiptStr);

                ter = new TransferEODReconciliation();
                ter.setCashOnHand(mobileCashReceipt);
                ter.setClassification(VaultTransactionType.MOBILE_CASH_RECEIPT.toString());
                ter.setEodTotal(mobileCashReceipt);
                ter.setEodDate(eodDate);
                ter.setLocationId(currentUser.getLocationId());
                ter.setUserId(currentUser.getUserId());
                ter.setReconciles(true);
                ter.setCreationTime(new Timestamp(System.currentTimeMillis()));

                fundsController.createReconciliation(ter);*/


                String mobileECBStr = request.getParameter("mobileECB");
                String mobileACBStr = request.getParameter("mobileACB");
                Double mobileECB = Double.valueOf(mobileECBStr);
                Double mobileACB = Double.valueOf(mobileACBStr);

                adjustmentAmount = mobileACB - mobileECB;
                if (adjustmentAmount == 0) {
                    reconciles = true;
                } else {
                    reconciles = false;
                }

                ter = new TransferEODReconciliation();
                ter.setCashOnHand(mobileACB);
                ter.setClassification(VaultTransactionType.MOBILE_CLOSING_BALANCE.toString());
                ter.setEodTotal(mobileECB);
                ter.setEodDate(eodDate);
                ter.setLocationId(currentUser.getLocationId());
                ter.setUserId(currentUser.getUserId());
                ter.setReconciles(reconciles);
                ter.setCreationTime(new Timestamp(System.currentTimeMillis()));

                fundsController.createReconciliation(ter);
            }

            String expectedClosingBalanceStr = request.getParameter("expectedClosingBalance");
            String actualClosingBalanceStr = request.getParameter("actualClosingBalance");
            Double expectedClosingBalance = Double.valueOf(expectedClosingBalanceStr);
            Double actualClosingBalance = Double.valueOf(actualClosingBalanceStr);

            adjustmentAmount = actualClosingBalance - expectedClosingBalance;
            if (adjustmentAmount == 0)
                reconciles = true;
            else
                reconciles = false;


//            Vault locationVault = fundsController.getVaultByLocationId(currentUser.getLocationId());
            Vault closingVault = new Vault();
            closingVault.setAdjustmentAmount(adjustmentAmount);
            closingVault.setAvailableCash(actualClosingBalance);
            closingVault.setLocationId(currentUser.getLocationId());
            closingVault.setTransferId(-1);
            closingVault.setTransactionReference(VaultTransactionType.CASH_RECONCILIATION.toString());
            closingVault.setAdjustmentType("-");
            closingVault.setClientFunds(0);
            closingVault.setCommunicationFee(0);
            closingVault.setMpsCost(0);
            closingVault.setLatest(true);
            closingVault.setTransactionTime(new Timestamp(System.currentTimeMillis()));
            closingVault.setUserId(currentUser.getUserId());
            String notes = request.getParameter("notes");
            if (notes == null || notes.trim().length() < 1) {
                closingVault.setAdjustmentNotes("CASH RECONCILIATION PERFORMED BY MANAGER.");
            } else {
                closingVault.setAdjustmentNotes(notes);
            }
            //and close the vault for today
            fundsController.updateLocationVault(closingVault);


        }

    } catch (Exception ex) {
        ex.printStackTrace();
    }

%>


<%--
@TODO - after the branch has been confirmed, and the closing balance set, no more transferValueses can take
place that day--%>
