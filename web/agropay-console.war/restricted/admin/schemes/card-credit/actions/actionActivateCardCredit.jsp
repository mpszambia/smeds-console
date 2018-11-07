<%@ page import="com.ads.agropay.console.services.ConsoleApplicationCore" %>
<%@ page import="com.ads.agropay.persistence.security.views.User" %>
<%@ page import="com.ads.agropay.persistence.views.RestResponse" %>
<%@ page contentType="text/html" %>

<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="sql" uri="http://java.sun.com/jsp/jstl/sql" %>
<%@ taglib prefix="util" uri="mps-util" %>
<util:noCache/>
<%

    String output = "-4|Unknown error.";

    try {

        User user = (User) session.getAttribute(User.SessionAttributeName);
        Long creditId = Long.valueOf(request.getParameter("creditId"));
        Boolean status = Boolean.valueOf(request.getParameter("status"));

        RestResponse<Boolean> restResponse =  ConsoleApplicationCore.getInstance().getCardManagementResource().updateCardCreditStatus(creditId,status,user.getUserId());
        if(restResponse.isSuccess()){
                output = "0|"+restResponse.getMessage();
        }else{
            output = "-1|"+restResponse.getMessage();
        }

    } catch (Exception ex) {
        ex.printStackTrace();
        output = "-4|Update failed. "+ex.getMessage();
    }
    out.print(output);

%>

