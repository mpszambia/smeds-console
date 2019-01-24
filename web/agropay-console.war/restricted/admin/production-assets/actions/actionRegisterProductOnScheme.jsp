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
        Long productId = Long.valueOf(request.getParameter("productId"));
        Long contractId = Long.valueOf(request.getParameter("contractId"));
        Double schemeCost = Double.valueOf(request.getParameter("schemeCost"));
        Integer allocation = Integer.valueOf(request.getParameter("allocation"));
        RestResponse<Long> restResponse = schemeResource.registerInput(productId, contractId, schemeId, allocation, schemeCost, currentUser.getUserId());
        if (restResponse.isSuccess()) {
            output = "0|" + restResponse.getMessage();
        } else {
            output = "1|" + restResponse.getMessage();
        }
    } catch (Exception ex) {
        ex.printStackTrace();
        output = "-1|" + ex.getMessage();
    }
    out.print(output);
%>
