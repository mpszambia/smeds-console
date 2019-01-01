<%@ page import="com.ads.agropay.console.services.ConsoleApplicationCore" %>
<%@ page import="com.ads.agropay.persistence.security.views.User" %>
<%@ page import="com.ads.agropay.persistence.views.RestResponse" %>
<%@ page import="com.ads.agropay.persistence.views.Scheme" %>
<%@ page contentType="text/html" %>

<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="sql" uri="http://java.sun.com/jsp/jstl/sql" %>
<%@ taglib prefix="util" uri="mps-util" %>
<util:noCache/>
<%

    String output = "-4|Unknown error.";
    try {

        User user = (User) session.getAttribute(User.SessionAttributeName);
        String farmerNrc = request.getParameter("farmerNrc");
        Scheme scheme = (Scheme) session.getAttribute(Scheme.class.getName());
        Double creditAmount = Double.valueOf(request.getParameter("creditAmount"));
        RestResponse<Long> restResponse =  ConsoleApplicationCore.getInstance().getSchemeResource().createSchemeCardCredit(farmerNrc,scheme.getSchemeId(),creditAmount,user.getUserId());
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

