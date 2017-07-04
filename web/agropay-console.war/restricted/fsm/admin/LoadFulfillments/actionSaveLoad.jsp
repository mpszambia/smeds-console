<%@ page import="com.mps.transfers.domain.business.FundsController" %>
<%@ page import="com.mps.transfers.domain.model.views.Vault" %>
<%@ page import="com.mps.transfers.security.web.business.SessionManager" %>
<%@ page import="com.mps.transfers.security.web.views.User" %>
<%@ page import="java.sql.Timestamp" %>
<%@ page contentType="text/html" %>

<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="sql" uri="http://java.sun.com/jsp/jstl/sql" %>

<%@ taglib prefix="actions" uri="mps-actions" %>


<%
    Double availableCash = (double) 0;
    Long locationId = null;
    Double actualBalance = (double) 0;
    String adjustmentType = "";
    User user = SessionManager.getCurrentSessionUser(request);

    String temp = request.getParameter("locationId");
    if (temp != null) {
        locationId = new Long(temp);
    }
    temp = request.getParameter("availableCash");
    if (temp != null && temp.length() > 0) {
        temp = temp.replaceAll(",", "");
        availableCash = new Double(temp);
    }
    temp = request.getParameter("actualBalance");
    if (temp != null && temp.length() > 0) {
        temp = temp.replaceAll(",", "");
        actualBalance = new Double(temp);
    }

    String notes = request.getParameter("notes");
    if (notes == null || notes.length() < 1) {
        notes = "Adjustment made by " + user.getUserNames();
    }
    assert locationId != null;
    //get the latest record for this location
    boolean ignore = false;
    double adjustmentAmount = actualBalance - availableCash;
    if (adjustmentAmount > 0) {
        adjustmentType = "CR";
    } else if (adjustmentAmount < 0) {
        adjustmentType = "DR";
    }
    if (adjustmentAmount != 0) {//ignore if neither less than or equal to 0
        try {
            FundsController fundsController = FundsController.getInstance();

            Vault vault = fundsController.getVaultByLocationId(locationId);
            vault.setAdjustmentAmount(adjustmentAmount);
            vault.setAdjustmentType(adjustmentType);
            vault.setAvailableCash(actualBalance);
            vault.setLocationId(locationId);
            vault.setLatest(true);
            vault.setTransactionReference("VAULT-ADJUSTMENT");
            vault.setTransactionTime(new Timestamp(System.currentTimeMillis()));
            vault.setUserId(user.getUserId());
            vault.setAdjustmentNotes(notes);
            vault.setClientFunds(0);
            vault.setMpsCost(0);
            vault.setTransactionFee(0);

            fundsController.updateLocationVault(vault);

        } catch (Exception ex) {
            ex.printStackTrace();
        }
    }

%>
<%--<script language="javascript">--%>
<%--window.location.replace(');--%>
<%--</script>--%>