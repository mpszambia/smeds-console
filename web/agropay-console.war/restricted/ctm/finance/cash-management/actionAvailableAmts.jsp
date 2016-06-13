<%@ page import="com.mps.transfers.Constants" %>
<%@ page import="com.mps.transfers.domain.business.interfaces.FundsControllerInterface" %>
<%@ page import="com.mps.transfers.domain.model.enums.CashBoxType" %>
<%@ page import="com.mps.transfers.domain.model.persistence.DatabaseConnector" %>
<%@ page import="com.mps.transfers.domain.model.views.CashBox" %>
<%@ page import="com.mps.transfers.security.web.views.Role" %>
<%@ page import="com.mps.transfers.security.web.views.User" %>
<%@ page import="com.mps.transfers.spring.SpringApplicationContext" %>
<%@ page import="java.sql.Connection" %>
<%@ page import="java.sql.ResultSet" %>
<%@ page import="java.sql.SQLException" %>
<%@ page import="java.sql.Statement" %>
<%@ taglib prefix="util" uri="mps-util" %>
<%--
  Created by IntelliJ IDEA.
  User: david.mulenga
  Date: Feb 25, 2011
  Time: 4:17:00 PM
  To change this template use File | Settings | File Templates.
--%>
<util:noCache/>
<%
    User currentUser = (User) session.getAttribute(User.SessionAttributeName);
    Long consultantId = new Long(request.getParameter("consultantId"));
    Long locationId = new Long(request.getParameter("locationId"));
    String type = request.getParameter("cashBoxType");
    CashBoxType cashBoxType = CashBoxType.resolve(type);
    String module = request.getParameter("module");
    session.setAttribute("myCashBoxId", consultantId);

    Boolean isCentralUser = false;
    //Central users can perform cash management on the branch vault
    //Non central users perform cash management on their cash box
    if (currentUser.isAdminUser() || currentUser.isManager() || currentUser.getCurrentRole().isCentralRole()) {
        isCentralUser = true;
    }

    Connection connection = null;
    Statement statement = null;
    ResultSet resultSet = null;

    try {

        String offlineModuleName = Constants.MODULE_OFFLINE;

        if (module != null && module.equalsIgnoreCase(offlineModuleName)) {
            /**
             * This is an offline operation, get location id as a parameter
             */
            String locationIdStr = request.getParameter("locationId");
            locationId = Long.parseLong(locationIdStr);
        } else {
            locationId = currentUser.getLocationId();
        }

        connection = DatabaseConnector.getConnection();
        FundsControllerInterface fundsController = (FundsControllerInterface) SpringApplicationContext.getApplicationContext().getBean("fundsController");

        CashBox cashBox = fundsController.getCashBoxByOwnerId(consultantId, cashBoxType);
        if (cashBox == null) {
            cashBox = new CashBox();
        }

        boolean hasCashBox = false;
        boolean managesVault = false;

        Role currentRole = currentUser.getCurrentRole();
        if (currentRole != null && currentRole.getRoleId() > 0) {
            hasCashBox = currentRole.isCashBoxRequired();
            managesVault = currentRole.isManagesVault();
        }


        Double vaultBalance = fundsController.getFundsAtLocation(locationId);
        double maxAdjustmentAmt = 0;

        //If the current user is a central users, the vault balance equals the branch vault balance minus the sum of the cash box balances
        //otherwise it equals the current user's cash box balance.

        if (managesVault || module.equalsIgnoreCase(offlineModuleName)) {
            String sqlCashBoxAmt = "SELECT SUM(availableCash) AS cashBoxTotal FROM transfers_cash_box " +
                    "WHERE locationId = " + locationId + " AND cashBoxType = '" + cashBoxType.getType() + "' AND latest = true AND active = true;";
            Double cashBoxTotal = Double.valueOf("0");
            statement = connection.createStatement();
            resultSet = statement.executeQuery(sqlCashBoxAmt);

            while (resultSet.next()) {
                cashBoxTotal = resultSet.getDouble("cashBoxTotal");
            }

            maxAdjustmentAmt = vaultBalance - cashBoxTotal;

        } else if (hasCashBox) {
            maxAdjustmentAmt = fundsController.getFundsAtCashBox(currentUser.getUserId(), cashBoxType);
        }


        out.print(cashBox.getAvailableCash() + "*" + vaultBalance + "*" + maxAdjustmentAmt);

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