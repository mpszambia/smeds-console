<%@ page import="com.mps.transfers.domain.business.interfaces.CashManagementRequestControllerInterface" %>
<%@ page import="com.mps.transfers.domain.model.enums.CashBoxType" %>
<%@ page import="com.mps.transfers.domain.model.enums.CashManagementRequestType" %>
<%@ page import="com.mps.transfers.domain.model.responses.CashManagementRequestResponse" %>
<%@ page import="com.mps.transfers.domain.model.views.CashManagementRequest" %>
<%@ page import="com.mps.transfers.security.web.business.SessionManager" %>
<%@ page import="com.mps.transfers.security.web.views.Role" %>
<%@ page import="com.mps.transfers.security.web.views.User" %>
<%@ page import="com.mps.transfers.spring.SpringApplicationContext" %>
<%@ page import="java.sql.Timestamp" %>
<%@ taglib prefix="util" uri="mps-util" %>

<util:noCache/>

<%
    try {
        User currentUser = SessionManager.getCurrentSessionUser(request);

        boolean hasCashBox;
        String cashBoxType = null;

        boolean managesVault = false;
        CashManagementRequestType requestType;
        Double amountRequested = (double) 0;
        long cashBoxId = currentUser.getUserId();

        cashBoxType = request.getParameter("cashBoxType");
        boolean mobileCashbox = CashBoxType.resolve(cashBoxType).equals(CashBoxType.MOBILE);

        Role currentRole = currentUser.getCurrentRole();
        if (currentRole != null && currentRole.getRoleId() > 0) {
            hasCashBox = currentRole.isCashBoxRequired();
            managesVault = currentRole.isManagesVault();
        }

        if (managesVault) {
            requestType = CashManagementRequestType.CONSULTANT_VAULT_TRANSFER_OUT;
            cashBoxId = new Long(request.getParameter("consultantId"));
            if (mobileCashbox) {
                requestType = CashManagementRequestType.AGENT_VAULT_TRANSFER_OUT;
            }
        } else {
            requestType = CashManagementRequestType.CONSULTANT_VAULT_TRANSFER_IN;
            if (mobileCashbox) {
                requestType = CashManagementRequestType.AGENT_VAULT_TRANSFER_IN;
            }
        }
        String temp = request.getParameter("amountRequested");
        if (temp != null && temp.length() > 0) {
            temp = temp.replaceAll(",", "");
            amountRequested = new Double(temp);
        }
        String cashSource = request.getParameter("cashSource");
        boolean isSourceVault = false;
        if (cashSource != null && cashSource.trim().equalsIgnoreCase("Vault")) {
            isSourceVault = true;
        }
        CashManagementRequest cashManagementRequest = new CashManagementRequest();
        cashManagementRequest.setCashManagementRequestType(requestType);
        cashManagementRequest.setAmountRequested(amountRequested);
        cashManagementRequest.setCashBoxId(cashBoxId);
        cashManagementRequest.setVaultId(currentUser.getLocationId());
        cashManagementRequest.setDateRequested(new Timestamp(System.currentTimeMillis()));
        cashManagementRequest.setUserId(currentUser.getUserId());
        cashManagementRequest.setSourceVault(isSourceVault);

        CashManagementRequestControllerInterface requestController = (CashManagementRequestControllerInterface) SpringApplicationContext.getApplicationContext().getBean("cashManagementRequestController");
        CashManagementRequestResponse requestResponse = requestController.createCashManagementRequest(cashManagementRequest);

        if (requestResponse.isRequestSuccessful()) {
            out.print("<font color=\"green\"> " + requestResponse.getMessage() + ".<br></font>");
        } else {
            out.print("<font color=\"red\"> " + requestResponse.getMessage() + ".</font>");
        }
    } catch (Exception ex) {
        ex.printStackTrace();
    }

%>