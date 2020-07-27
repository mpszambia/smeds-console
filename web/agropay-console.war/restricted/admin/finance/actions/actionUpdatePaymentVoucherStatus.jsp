<%@ page import="com.ads.agropay.console.services.ConsoleApplicationCore" %>
<%@ page import="com.ads.agropay.persistence.rest.resources.PaymentVoucherResource" %>
<%@ page import="com.ads.agropay.persistence.security.views.User" %>
<%@ page import="com.ads.agropay.persistence.views.RestResponse" %>
<%@ page import="com.ads.agropay.persistence.views.enums.GlobalTransactionStatus" %>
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
    try {
        //check if within bounds
        RestResponse<Boolean> restResponse = new RestResponse<>();
        User currentUser = (User) session.getAttribute(User.SessionAttributeName);
        PaymentVoucherResource paymentVoucherResource = ConsoleApplicationCore.getInstance().getPaymentVoucherResource();
        String compoundId = request.getParameter("voucherId");
        String status = null;
        Long voucherId = null;
        GlobalTransactionStatus currentStatus = null;
        if(compoundId.contains("@")) {
            String[] values = compoundId.split("@");
            voucherId = Long.valueOf(values[0]);
            status = values[1];
            currentStatus = GlobalTransactionStatus.resolve(status);
        }else{
            voucherId = Long.valueOf(compoundId);
            currentStatus = GlobalTransactionStatus.VOUCHERED;
        }

        if(currentStatus == GlobalTransactionStatus.VOUCHERED){
            //we need to approve it
            restResponse = paymentVoucherResource.approve(voucherId,currentUser.getUserId());
        }else if(currentStatus == GlobalTransactionStatus.VOUCHER_PENDING_PAYMENT){
            //we need to move it into the next phase
            restResponse = paymentVoucherResource.pay(voucherId,currentUser.getUserId());
        }else if(currentStatus == GlobalTransactionStatus.PAYMENT_INITIATED){
            //we need to move it into the next phase
            restResponse = paymentVoucherResource.paid(voucherId,currentUser.getUserId());
        }else if(currentStatus == GlobalTransactionStatus.EFT_GENERATED){
            //we need to move it into the next phase
            restResponse = paymentVoucherResource.reconciled(voucherId,currentUser.getUserId());
        }
        if (restResponse.isSuccess()) {
            output = "0|Success";
        } else {
            //some disaster at the db end
            output = "4|" + restResponse.getMessage();
        }
    } catch (Exception ex) {
        output = "-4|Internal server error. " + ex.getMessage() + ".";
        ex.printStackTrace();
    }
    out.print(output);

%>