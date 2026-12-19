<%@ page import="com.ads.agropay.console.services.ConsoleApplicationCore" %>
<%@ page import="com.ads.agropay.persistence.rest.resources.RetailTransactionsResource" %>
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
        RetailTransactionsResource retailTransactionsResource = ConsoleApplicationCore.getInstance().getRetailTransactionsResource();
       String value = request.getParameter("lineItemId");
        Long lineItemId = Long.valueOf(value);
        GlobalTransactionStatus globalTransactionStatus = GlobalTransactionStatus.resolve(request.getParameter("status"));
        //check if within bounds
        RestResponse<Boolean> restResponse = null;
        //register this provider on the scheme
        if(globalTransactionStatus==GlobalTransactionStatus.VOIDED) {
            restResponse = retailTransactionsResource.voidRetailTransactionLineItem(lineItemId);
        }else if(globalTransactionStatus==GlobalTransactionStatus.PENDING){
            restResponse = retailTransactionsResource.validRetailTransactionLineItem(lineItemId);
        }
        if (restResponse != null) {
            if (restResponse.isSuccess()) {
                output = "0|Success";
            } else {
                //some disaster at the db end
                output = "4|" + restResponse.getMessage();
            }
        }
    } catch (Exception ex) {
        output = "-4|Internal server error. " + ex.getMessage() + ".";
        ex.printStackTrace();
    }
    out.print(output);

%>