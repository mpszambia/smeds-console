<%@ page import="com.ads.agropay.persistence.security.views.User" %>
<%@ page import="com.mps.transfers.domain.business.interfaces.FundsControllerInterface" %>
<%@ page import="com.mps.transfers.domain.model.persistence.DatabaseConnector" %>
<%@ page import="com.mps.transfers.domain.model.views.Vault" %>
<%@ page import="com.mps.transfers.security.web.business.SessionManager" %>
<%@ page import="com.mps.transfers.spring.SpringApplicationContext" %>
<%@ page import="org.hibernate.Session" %>
<%@ page import="java.sql.Connection" %>
<%@ page import="java.sql.PreparedStatement" %>
<%@ page import="java.sql.ResultSet" %>
<%@ page import="java.sql.Statement" %>
<%@ page contentType="text/html" %>

<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="sql" uri="http://java.sun.com/jsp/jstl/sql" %>
<%@ taglib prefix="util" uri="mps-util" %>
<%@ taglib prefix="actions" uri="mps-actions" %>

<util:noCache/>

<%
    Session hbmSession = null;
    Connection connection = null;
    PreparedStatement pstmt = null;
    Statement statement;
    ResultSet resultSet = null;
    try {
        FundsControllerInterface fundsController = (FundsControllerInterface) SpringApplicationContext.getApplicationContext().getBean("fundsController");
        connection = DatabaseConnector.getConnection();

        Double locationCash = (double) 0;
        Long locationId = null;
        Double injectionAmount = (double) 0;
        User user = SessionManager.getCurrentSessionUser(request);

        String temp = request.getParameter("locationId");
        if (temp != null) {
            locationId = new Long(temp);
        }
        temp = request.getParameter("locationCash");
        if (temp != null && temp.length() > 0) {
            temp = temp.replaceAll(",", "");
            locationCash = new Double(temp);
        }
        temp = request.getParameter("injectionAmount");
        if (temp != null && temp.length() > 0) {
            temp = temp.trim();
            temp = temp.replaceAll(",", "");
            injectionAmount = new Double(temp);
        }

        String notes = request.getParameter("notes");
        if (notes == null || notes.length() < 1) {
            notes = "TRANSFER-IN";
        }
        assert locationId != null;
        //get the latest record for this location
        Vault vault = fundsController.getVaultByLocationId(locationId);
        long transferId = 0;

        if (vault == null) {

            //no entries in system for this location
            vault = new Vault();
            //we need a transfer id to reference in vault table

            String query = "select min(transferId) as transferId from transfers where destLocationId = ?";
            pstmt = connection.prepareStatement(query);
            pstmt.setLong(1, locationId);
            resultSet = pstmt.executeQuery();
            if (resultSet.next()) {
                transferId = resultSet.getLong("transferId");
            }
            vault.setTransferId(transferId);
        }

        //VaultDAO.updateLocationVault(vault);
        fundsController.transferIn(locationId, vault.getTransferId(), injectionAmount, notes, user.getUserId());
        Double newBalance = vault.getAvailableCash() + injectionAmount;

        String sqlCashBoxAmt = "SELECT SUM(availableCash) AS cashBoxTotal FROM transfers_cash_box " +
                "WHERE locationId = " + locationId + " AND latest = true;";

        Double cashBoxTotal = Double.valueOf("0");

        statement = connection.createStatement();
        resultSet = statement.executeQuery(sqlCashBoxAmt);

        while (resultSet.next()) {
            cashBoxTotal = resultSet.getDouble("cashBoxTotal");
        }

        Double availableCash = newBalance - cashBoxTotal;
        out.print(newBalance + "*" + availableCash);

    } catch (Exception ex) {
        ex.printStackTrace();
    } finally {
        try {
            if (resultSet != null)
                resultSet.close();
            if (pstmt != null)
                pstmt.close();
            if (connection != null)
                connection.close();

        } catch (Exception ex) {
            ex.printStackTrace();
        }
    }

%>
