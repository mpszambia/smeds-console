<%@ page import="com.mps.transfers.domain.business.interfaces.FundsControllerInterface" %>
<%@ page import="com.mps.transfers.domain.business.interfaces.SecurityControllerInterface" %>
<%@ page import="com.mps.transfers.domain.model.enums.CashBoxType" %>
<%@ page import="com.mps.transfers.domain.model.enums.TransferLifeCycleStates" %>
<%@ page import="com.mps.transfers.domain.model.enums.VaultAdjustmentType" %>
<%@ page import="com.mps.transfers.domain.model.enums.VaultTransactionType" %>
<%@ page import="com.mps.transfers.domain.model.persistence.DatabaseConnector" %>
<%@ page import="com.mps.transfers.domain.model.views.CashBox" %>
<%@ page import="com.mps.transfers.security.web.views.User" %>
<%@ page import="com.mps.transfers.spring.SpringApplicationContext" %>
<%@ page import="org.hibernate.Session" %>
<%@ page import="java.sql.Connection" %>
<%@ page import="java.sql.ResultSet" %>
<%@ page import="java.sql.SQLException" %>
<%@ page import="java.sql.Statement" %>
<%@ taglib prefix="util" uri="mps-util" %>
<%--
  Created by IntelliJ IDEA.
  User: david.mulenga
  Date: Mar 16, 2011
  Time: 2:16:08 PM
  To change this template use File | Settings | File Templates.
--%>
<util:noCache/>
<%
    Long consultantId = Long.valueOf(request.getParameter("consultantId"));
    CashBoxType cashBoxType = CashBoxType.resolve(request.getParameter("cashBoxType"));
    Long locationId = new Long(request.getParameter("locationId"));
    User currentUser = (User) session.getAttribute(User.SessionAttributeName);

    Boolean isCentralUser = false;
    //Central users can perform cash management on the branch vault
    //Non central users perform cash management on their cash box
    if (currentUser.isAdminUser() || currentUser.isManager() || currentUser.getCurrentRole().isCentralRole()) {
        isCentralUser = true;
    }

    Session hbmSession = null;
    Connection connection = null;
    Statement statement = null;
    ResultSet resultSet = null;

    try {

        connection = DatabaseConnector.getConnection();
        FundsControllerInterface fundsController = (FundsControllerInterface) SpringApplicationContext.getApplicationContext().getBean("fundsController");
        SecurityControllerInterface securityController = (SecurityControllerInterface) SpringApplicationContext.getApplicationContext().getBean("securityController");
        User cashBoxId = securityController.getUserById(consultantId);

        int ST_DISBURSED = TransferLifeCycleStates.ST_DISBURSED;

        String openingBalanceQuery = "SELECT tbx.availableCash AS 'openingBalance' FROM transfers_vault tv,transfers_cash_box tbx " +
                "WHERE tv.vaultId = tbx.vaultId AND tbx.consultantId = " + consultantId + " AND tbx.locationId = " + locationId +
                " AND tv.transactionReference = '" + VaultTransactionType.CASH_BOX_OPENING_BALANCE.toString() + "' AND DATE(tbx.transactionTime) = DATE(NOW()) AND tbx.cashBoxType = '" + cashBoxType.getType() + "'";

        String cashInjectionQuery = "SELECT SUM(tbx.adjustmentAmount) AS 'cashInjection' FROM transfers_cash_box tbx, transfers_vault tv " +
                "WHERE tv.vaultId = tbx.vaultId AND tv.transactionReference = '" + VaultTransactionType.CASH_BOX_CASH_ALLOCATION.toString() + "' " +
                "AND tbx.locationId = " + locationId + " AND tbx.consultantId = " + consultantId + " AND DATE(tv.transactionTime) = DATE(NOW()) AND tbx.cashBoxType = '" + cashBoxType.getType() + "'";

        String in_branch_cashInQuery = "SELECT SUM(tv.adjustmentAmount) AS 'cashIn' FROM transfers_vault tv, transfers_details td,transfers_cash_box tbx " +
                "WHERE td.transferNumber = tv.transactionReference AND tv.vaultId = tbx.vaultId AND tv.adjustmentType = '" + VaultAdjustmentType.CREDIT.toString() + "' AND tv.cancelled=false AND  tv.transactionReference <> '" + VaultTransactionType.TRANSFER_IN.toString() + "' " +
                "AND DATE(tv.transactionTime) = DATE(NOW()) AND tv.locationId = " + locationId + " AND td.latest = TRUE AND tbx.consultantId = " + consultantId + " AND tbx.cashBoxType = '" + cashBoxType.getType() + "'";

        String in_branch_cashOutQuery = "SELECT SUM(tv.adjustmentAmount) AS 'cashOut' FROM transfers_vault tv, transfers_details td, transfers_cash_box tbx " +
                "WHERE td.transferNumber = tv.transactionReference AND td.latest = true AND tv.vaultId = tbx.vaultId AND tv.adjustmentType = '" + VaultAdjustmentType.DEBIT.toString() + "' AND cancelled = false  AND tv.transactionReference <> '" + VaultTransactionType.TRANSFER_OUT + "' AND DATE(tv.transactionTime) = DATE(NOW()) AND td.reversal = false " +
                "AND tv.locationId = " + locationId + " AND tbx.consultantId = " + consultantId + " AND tbx.cashBoxType = '" + cashBoxType.getType() + "'";

        String cashReceiptQuery = "SELECT SUM(tbx.adjustmentAmount) AS 'cashReceipt' FROM transfers_vault tv,transfers_cash_box tbx " +
                "WHERE tv.vaultId = tbx.vaultId AND tv.transactionReference = '" + VaultTransactionType.CASH_BOX_CASH_RECEIPT.toString() + "' AND DATE(tv.transactionTime) = DATE(NOW()) " +
                "AND tv.locationId = " + locationId + " AND tbx.consultantId = " + consultantId + " AND tbx.cashBoxType = '" + cashBoxType.getType() + "'";

        String in_branch_reversalsQuery = "SELECT SUM(transactionReference) AS 'reversals' FROM transfers_details td, transfers_vault tv,transfers_cash_box tbx " +
                "WHERE td.transferNumber = tv.transactionReference AND td.latest = true AND tv.vaultId = tbx.vaultId AND td.reversal = true AND DATE(creationTime) = DATE(NOW())  AND tv.adjustmentType = '" + VaultAdjustmentType.DEBIT.toString() + "' AND td.collected = true " +
                "AND tv.locationId = 34 AND tbx.consultantId = " + consultantId + " AND tbx.cashBoxType = '" + cashBoxType.getType() + "'";

        String cancellationsQuery = "SELECT SUM(tv.adjustmentAmount) AS cancellations FROM transfers_vault tv,transfers_cash_box tbx " +
                "WHERE tv.vaultId = tbx.vaultId AND tv.cancelled=true AND tv.adjustmentType = '" + VaultAdjustmentType.DEBIT.toString() + "' AND DATE(tv.transactionTime) = DATE(NOW()) " +
                "AND tv.locationId = " + locationId + " AND tbx.consultantId = " + consultantId + " AND tbx.cashBoxType = '" + cashBoxType.getType() + "'";


        statement = connection.createStatement();
        resultSet = statement.executeQuery(openingBalanceQuery);

        double openingBalance = 0;

        while (resultSet.next()) {
            openingBalance = resultSet.getDouble("openingBalance");
        }

        statement = connection.createStatement();
        resultSet = statement.executeQuery(cashInjectionQuery);

        double cashInjection = 0;

        while (resultSet.next()) {
            cashInjection = resultSet.getDouble("cashInjection");
        }


        statement = connection.createStatement();
        resultSet = statement.executeQuery(in_branch_cashInQuery);

        double cashIn = 0;

        while (resultSet.next()) {
            cashIn = resultSet.getDouble("cashIn");
        }

        statement = connection.createStatement();
        resultSet = statement.executeQuery(in_branch_cashOutQuery);

        double cashOut = 0;

        while (resultSet.next()) {
            cashOut = resultSet.getDouble("cashOut");
        }

        statement = connection.createStatement();
        resultSet = statement.executeQuery(cashReceiptQuery);

        double cashReceipt = 0;

        while (resultSet.next()) {
            cashReceipt = resultSet.getDouble("cashReceipt");
        }

        statement = connection.createStatement();
        resultSet = statement.executeQuery(in_branch_reversalsQuery);

        double reversals = 0;

        while (resultSet.next()) {
            reversals = resultSet.getDouble("reversals");
        }

        statement = connection.createStatement();
        resultSet = statement.executeQuery(cancellationsQuery);

        double cancellations = 0;

        while (resultSet.next()) {
            cancellations = resultSet.getDouble("cancellations");
        }

        CashBox cashBox = fundsController.getCashBoxByOwnerId(consultantId, cashBoxType);
        if (cashBox == null) {
            cashBox = new CashBox();
        }

        Double vaultBalance = Double.valueOf("0");
        Double maxAdjustmentAmt;

        //If the current user is a central users, the vault balance equals the branch vault balance minus the sum of the cash box balances
        //otherwise it equals the current user's cash box balance.
        if (isCentralUser) {
            vaultBalance = fundsController.getFundsAtLocation(locationId);

            String sqlCashBoxAmt = "SELECT SUM(availableCash) AS cashBoxTotal FROM transfers_cash_box tcb " +
                    "WHERE locationId = " + locationId + " AND latest = true AND active = true AND tcb.cashBoxType = '" + cashBoxType.getType() + "'";

            Double cashBoxTotal = Double.valueOf("0");

            statement = connection.createStatement();
            resultSet = statement.executeQuery(sqlCashBoxAmt);

            while (resultSet.next()) {
                cashBoxTotal = resultSet.getDouble("cashBoxTotal");
            }

            maxAdjustmentAmt = vaultBalance - cashBoxTotal;
        } else {
            CashBox operatorCashBox = fundsController.getCashBoxByOwnerId(currentUser.getUserId(), cashBoxType);
            if (cashBox != null) {
                maxAdjustmentAmt = operatorCashBox.getAvailableCash();
            } else {
                maxAdjustmentAmt = Double.valueOf("0");
            }
        }
        String owner = cashBoxId.getFirstName() + " " + cashBoxId.getLastName();
        out.print(openingBalance + "*" + cashInjection + "*" + cashIn + "*" + cashOut + "*" + cashReceipt + "*" + reversals + "*" + cancellations + "*" + cashBox.getAvailableCash() + "*" + vaultBalance + "*" + maxAdjustmentAmt + "*" + owner);

    } catch (Exception ex) {
        ex.printStackTrace();
    } finally {

        try {
            if (resultSet != null)
                resultSet.close();
            if (statement != null)
                statement.close();
            if (connection != null)
                connection.close();

        } catch (SQLException sqe) {
            sqe.printStackTrace();
        }
    }

%>