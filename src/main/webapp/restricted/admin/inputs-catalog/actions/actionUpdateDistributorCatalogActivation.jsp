<%@ page import="com.ads.agropay.console.services.ConsoleApplicationCore" %>
<%@ page import="com.ads.agropay.persistence.rest.resources.InputsResource" %>
<%@ page import="com.ads.agropay.persistence.security.views.User" %>
<%@ page import="com.ads.agropay.persistence.views.InputCatalog" %>
<%@ page import="com.ads.agropay.persistence.views.RestResponse" %>
<%@ page contentType="text/html" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="sql" uri="http://java.sun.com/jsp/jstl/sql" %>
<%@ taglib prefix="util" uri="mps-util" %>

<util:noCache/>
<%
    String output = "0|";
    try {
        User currentUser = (User) session.getAttribute(User.SessionAttributeName);
        InputCatalog inputCatalog = null;
        InputsResource inputsResource = ConsoleApplicationCore.getInstance().getInputsResource();
        Long distributorId = Long.valueOf(request.getParameter("distributorId"));
        Boolean state = Boolean.valueOf(request.getParameter("state"));
        RestResponse<Integer> payloadResponse = inputsResource.updateDistributorProductsInCatalog(distributorId,state,currentUser.getUserId());
        if(payloadResponse.isSuccess()){
            output = "0|" + payloadResponse.getMessage();
        }else{
            output = "-11|" + payloadResponse.getMessage();
        }
    } catch (Exception ex) {
    ex.printStackTrace();
    output = "-1|" + ex.getMessage();
    }
    System.out.println("output ==> " + output);
    out.print(output);
%>
