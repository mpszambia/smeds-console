<%@ page import="com.mps.transfers.domain.business.interfaces.CashManagementRequestControllerInterface" %>
<%@ page import="com.mps.transfers.domain.business.interfaces.FundsControllerInterface" %>
<%@ page import="com.mps.transfers.domain.model.enums.CashManagementRequestType" %>
<%@ page import="com.mps.transfers.domain.model.enums.Source" %>
<%@ page import="com.mps.transfers.domain.model.enums.VaultTransactionType" %>
<%@ page import="com.mps.transfers.domain.model.responses.CashManagementRequestResponse" %>
<%@ page import="com.mps.transfers.domain.model.views.CashManagementRequest" %>
<%@ page import="com.mps.transfers.domain.model.views.TransferEODReconciliation" %>
<%@ page import="com.mps.transfers.security.web.views.User" %>
<%@ page import="com.mps.transfers.spring.SpringApplicationContext" %>
<%@ page import="java.sql.Timestamp" %>
<%@ taglib prefix="util" uri="mps-util" %>

<util:noCache/>

<%

    try {

        Long requestId = new Long(request.getParameter("requestId"));
        User currentUser = (User) session.getAttribute(User.SessionAttributeName);
        CashManagementRequestControllerInterface requestController = (CashManagementRequestControllerInterface) SpringApplicationContext.getApplicationContext().getBean("cashManagementRequestController");
        FundsControllerInterface fundsControllerInterface = (FundsControllerInterface) SpringApplicationContext.getApplicationContext().getBean("fundsController");
        boolean mobileCashbox = false;
        CashManagementRequestResponse requestResponse = requestController.approveRequest(requestId, currentUser.getUserId(), Source.WEB_CLIENT);
        CashManagementRequest cashManagementRequest = requestResponse.getPayLoad();
        mobileCashbox = cashManagementRequest.getCashManagementRequestType() == CashManagementRequestType.AGENT_VAULT_TRANSFER_IN;

        if (mobileCashbox) {
            //its a mobile request and needs to be indicated correctly by registering a value in the reconciliation table
            TransferEODReconciliation ter = new TransferEODReconciliation();
            ter.setCashOnHand(cashManagementRequest.getAmountRequested());
            ter.setClassification(VaultTransactionType.MOBILE_CASH_RECEIPT.toString());
            ter.setEodTotal(cashManagementRequest.getAmountRequested());
            ter.setEodDate(new java.sql.Date(System.currentTimeMillis()));
            ter.setLocationId(currentUser.getLocationId());
            ter.setUserId(currentUser.getUserId());
            ter.setReconciles(true);
            ter.setCreationTime(new Timestamp(System.currentTimeMillis()));
            fundsControllerInterface.createReconciliation(ter);
        }


        if (requestResponse.isRequestSuccessful()) {
            out.print("<font color=\"green\">" + requestResponse.getMessage() + "</font>");
        } else {
            out.print("<font color=\"red\">" + requestResponse.getMessage() + "</font>");
        }


    } catch (Exception ex) {
        ex.printStackTrace();
    }

%>