<%@ page import="com.ads.agropay.console.services.ConsoleApplicationCore" %>
<%@ page import="com.ads.agropay.persistence.rest.resources.SchemeResource" %>
<%@ page import="com.ads.agropay.persistence.security.views.User" %>
<%@ page import="com.ads.agropay.persistence.views.RestResponse" %>
<%@ page contentType="text/html" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="sql" uri="http://java.sun.com/jsp/jstl/sql" %>
<%@ taglib prefix="util" uri="mps-util" %>

<util:noCache/>
<%
    long locationId = -1;
    String output = "0|";
    try {
        User currentUser = (User) session.getAttribute(User.SessionAttributeName);

        SchemeResource schemeResource = ConsoleApplicationCore.getInstance().getSchemeResource();
        Long schemeId = Long.valueOf(request.getParameter("schemeId"));
        Long beneficiaryId = Long.valueOf(request.getParameter("beneficiaryId"));
        RestResponse<Long> restResponse = schemeResource.registerFarmer(beneficiaryId, schemeId, currentUser.getUserId());
        if (restResponse.isSuccess()) {
            output = "0|"+restResponse.getMessage();
            //New location has been created. Initiate other artefacts that may go along with it for location

        }else{
            output = "1|"+restResponse.getMessage();
        }
    } catch (Exception ex) {
        ex.printStackTrace();
    }
    System.out.println("output = " + output);
    out.print(output);


%>
