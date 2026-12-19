<%@ page import="com.ads.agropay.console.services.ConsoleApplicationCore" %>
<%@ page import="com.ads.agropay.persistence.rest.resources.PaymentVoucherResource" %>
<%@ page import="com.ads.agropay.persistence.security.views.User" %>
<%@ page import="com.ads.agropay.persistence.views.RestResponse" %>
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
    RestResponse<Boolean> creationResponse = null;
    try {
        PaymentVoucherResource paymentVoucherResource = ConsoleApplicationCore.getInstance().getPaymentVoucherResource();
        Long voucherId = Long.valueOf(request.getParameter("voucherId"));
        Long scheduleId = Long.valueOf(request.getParameter("scheduleId"));
        boolean state = Boolean.parseBoolean(request.getParameter("state"));
        if(state) {
            creationResponse = paymentVoucherResource.addPaymentVoucherToPaymentSchedule(voucherId, scheduleId, currentUser.getUserId());
        }else{
            creationResponse = paymentVoucherResource.removePaymentVoucherFromPaymentSchedule(voucherId, scheduleId, currentUser.getUserId());

        }
        if(creationResponse.isSuccess()) {
            //create a new entry business link entry
            output = "0|Success";
        } else {
            //some disaster at the db end
            output = "4|" + creationResponse.getMessage();
        }

    }catch (Exception ex) {
        output = "-4|Internal server error. "+ex.getMessage()+".";
        ex.printStackTrace();
    }
    out.print(output);

%>