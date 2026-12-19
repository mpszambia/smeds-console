<%@ page import="com.ads.agropay.console.services.ConsoleApplicationCore" %>
<%@ page import="com.ads.agropay.persistence.rest.resources.SchemeResource" %>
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
    try {
        SchemeResource schemeResource = ConsoleApplicationCore.getInstance().getSchemeResource();
        String schemeName = request.getParameter("schemeName");
        Long schemeOwnerId = Long.valueOf(request.getParameter("schemeOwnerId"));
        String schemeType = request.getParameter("schemeType");
        String farmerVisibility = request.getParameter("farmerVisibility");
        Double schemeCapital = Double.valueOf(request.getParameter("schemeCapital"));
        Long commodityId = Long.valueOf(request.getParameter("commodityId"));

        RestResponse<Long> creationResponse = schemeResource.create(schemeName, commodityId, schemeType, farmerVisibility,schemeCapital, schemeOwnerId, currentUser.getUserId());
        if (creationResponse.isSuccess()) {
            //create a new entry business link entry
            output = "0|Success";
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