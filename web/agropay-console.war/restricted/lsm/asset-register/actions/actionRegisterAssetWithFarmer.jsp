<%@ page import="com.ads.agropay.console.services.ConsoleApplicationCore" %>
<%@ page import="com.ads.agropay.persistence.rest.resources.SchemeResource" %>
<%@ page import="com.ads.agropay.persistence.security.views.User" %>
<%@ page import="com.ads.agropay.persistence.views.RestResponse" %>
<%@ page import="com.ads.agropay.persistence.views.Scheme" %>
<%@ page contentType="text/html" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="sql" uri="http://java.sun.com/jsp/jstl/sql" %>
<%@ taglib prefix="util" uri="mps-util" %>

<util:noCache/>
<%
    String output = "0|";
    try {
        User currentUser = (User) session.getAttribute(User.SessionAttributeName);
        Scheme scheme = (Scheme) session.getAttribute(Scheme.class.getName());
        SchemeResource schemeResource = ConsoleApplicationCore.getInstance().getSchemeResource();
        Long schemeId = scheme.getSchemeId();
        Long beneficiaryId = Long.valueOf(request.getParameter("beneficiaryId"));
        Boolean state = Boolean.valueOf(request.getParameter("state"));
        RestResponse<Long> restResponse = null;
        RestResponse<Boolean> deregisterResponse = null;
        if (state) {
            restResponse = schemeResource.registerFarmer(beneficiaryId, schemeId, currentUser.getUserId());
            if (restResponse.isSuccess()) {
                output = "0|" + restResponse.getMessage();
            } else {
                output = "1|" + restResponse.getMessage();
            }
        } else {
            deregisterResponse = schemeResource.deRegisterFarmer(beneficiaryId, schemeId);
            if (deregisterResponse.isSuccess()) {
                output = "0|" + deregisterResponse.getMessage();
            } else {
                output = "1|" + deregisterResponse.getMessage();
            }
        }

    } catch (Exception ex) {
        ex.printStackTrace();
        output = "-1|" + ex.getMessage();
    }
    System.out.println("output ==> " + output);
    out.print(output);
%>
