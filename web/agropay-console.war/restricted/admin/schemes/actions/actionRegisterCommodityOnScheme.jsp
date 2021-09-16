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
        boolean success = false;
        String message = null;
        User currentUser = (User) session.getAttribute(User.SessionAttributeName);
        Scheme scheme = (Scheme) session.getAttribute(Scheme.class.getName());
        SchemeResource schemeResource = ConsoleApplicationCore.getInstance().getSchemeResource();
        Long schemeId = scheme.getSchemeId();
        Long commodityId = Long.valueOf(request.getParameter("commodityId"));
        String contractId = request.getParameter("contractId");
        Double purchasePrice = Double.valueOf(request.getParameter("purchasePrice"));
        boolean state = Boolean.parseBoolean(request.getParameter("state"));
        if(state) {
            RestResponse<Long> restResponse = schemeResource.registerCommodity(commodityId, 0L, schemeId, purchasePrice, currentUser.getUserId());
            success = restResponse.isSuccess();
            message = restResponse.getMessage();
        }else{
            RestResponse<Boolean> restResponse = schemeResource.deRegisterCommodity(commodityId,schemeId,currentUser.getUserId());
            success = restResponse.isSuccess();
            message = restResponse.getMessage();
        }
        if (success) {
            output = "0|" + message;
        } else {
            output = "1|" + message;
        }
    } catch (Exception ex) {
        ex.printStackTrace();
        output = "-1|" + ex.getMessage();
    }
    out.print(output);
%>
