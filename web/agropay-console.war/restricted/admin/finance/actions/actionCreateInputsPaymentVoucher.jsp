<%@ page import="com.ads.agropay.console.services.ConsoleApplicationCore" %>
<%@ page import="com.ads.agropay.persistence.rest.resources.BankConfirmationListResource" %>
<%@ page import="com.ads.agropay.persistence.rest.resources.PaymentVoucherResource" %>
<%@ page import="com.ads.agropay.persistence.rest.resources.RetailTransactionsResource" %>
<%@ page import="com.ads.agropay.persistence.security.views.User" %>
<%@ page import="com.ads.agropay.persistence.views.RestResponse" %>
<%@ page import="com.ads.agropay.persistence.views.RetailTransaction" %>
<%@ page import="com.ads.agropay.persistence.views.enums.PayeeType" %>
<%@ page import="com.ads.agropay.persistence.views.enums.PaymentVoucherType" %>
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
        PaymentVoucherResource bankConfirmationListResource = ConsoleApplicationCore.getInstance().getPaymentVoucherResource();
        RetailTransactionsResource retailTransactionsResource = ConsoleApplicationCore.getInstance().getRetailTransactionsResource();
        Long payeeId = Long.valueOf(request.getParameter("organizationId"));
        Double value = Double.valueOf(request.getParameter("totalValue"));
        String payeeType = PayeeType.ENTITY.getType();
        Long createdBy = currentUser.getUserId();
        String voucherType = PaymentVoucherType.INPUT_PAYMENT_VOUCHER.getType();

        RestResponse<Long> creationResponse = bankConfirmationListResource.create(payeeId,payeeType,createdBy,voucherType,value);
        if (creationResponse.isSuccess()) {
            Long voucherId = creationResponse.getPayload();
            List<RetailTransaction> retailTransactions = (List<RetailTransaction>) session.getAttribute(RetailTransaction.class.getName());
            long transactionId = 0;
            for (RetailTransaction retailTransaction : retailTransactions) {
                transactionId = retailTransaction.getTransactionId();
                retailTransactionsResource.setRetailTransactionPaymentVoucher(transactionId,voucherId);
            }
            output = "0|Success";
            session.setAttribute(RetailTransaction.class.getName(),new ArrayList<RetailTransaction>());
            //update the transactions related to this record
        } else {
            //some disaster at the db end
            output = "4|" + creationResponse.getMessage();
        }

    } catch (Exception ex) {
        output = "-4|Internal server error. " + ex.getMessage() + ".";
        ex.printStackTrace();
    }
    out.print(output);

%>