<%@ page import="com.ads.agropay.console.services.ConsoleApplicationCore" %>
<%@ page import="com.ads.agropay.persistence.rest.resources.BankConfirmationListResource" %>
<%@ page import="com.ads.agropay.persistence.rest.resources.RetailTransactionsResource" %>
<%@ page import="com.ads.agropay.persistence.security.views.User" %>
<%@ page import="com.ads.agropay.persistence.views.RestResponse" %>
<%@ page import="com.ads.agropay.persistence.views.RetailTransaction" %>
<%@ page import="com.ads.agropay.persistence.views.enums.GlobalTransactionStatus" %>
<%@ page import="java.util.ArrayList" %>
<%@ page import="java.util.List" %>
<%--
 Created by IntelliJ IDEA.
 User: marcus.achiume
 Date: Oct 2, 2012
 Time: 2:19:41 PM
 To change this template use File | Settings | File Templates.
--%>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="util" uri="mps-util" %>
<util:noCache/>
<%
    String output = "-4|Unknown error.";

    User currentUser = (User) session.getAttribute(User.SessionAttributeName);
    try {
        BankConfirmationListResource bankConfirmationListResource = ConsoleApplicationCore.getInstance().getBankConfirmationListResource();
        RetailTransactionsResource retailTransactionsResource = ConsoleApplicationCore.getInstance().getRetailTransactionsResource();

        Long retailerId = Long.valueOf(request.getParameter("organizationId"));
        Long voucherId = Long.valueOf(request.getParameter("voucherId"));
        GlobalTransactionStatus currentStatus = null;
        List<RetailTransaction> rejectedTransactions  = retailTransactionsResource.getRetailTransactionsInPaymentVoucher(voucherId).getPayload().getValues();
        if(rejectedTransactions!=null) {
            for (RetailTransaction rejectedTransaction : rejectedTransactions) {
                currentStatus = rejectedTransaction.getStatus();
                if(currentStatus==GlobalTransactionStatus.VOUCHER_PENDING_PAYMENT) {//still in  vouchered state, then this has been rejected
                    retailTransactionsResource.updateRetailTransactionStatus(rejectedTransaction.getTransactionId(), GlobalTransactionStatus.PENDING.getStatus());
                }
            }
        }

        Long createdBy = currentUser.getUserId();
        RestResponse<Long> authorizationResponse = bankConfirmationListResource.authorize(voucherId,createdBy);
        if (authorizationResponse.isSuccess()) {
            output = "0|Success";
            session.setAttribute(RetailTransaction.class.getName(),new ArrayList<RetailTransaction>());
            //update the transactions related to this record
        } else {
            //some disaster at the db end
            output = "4|" + authorizationResponse.getMessage();
        }

    } catch (Exception ex) {
        output = "-4|Internal server error. " + ex.getMessage() + ".";
        ex.printStackTrace();
    }
    out.print(output);

%>