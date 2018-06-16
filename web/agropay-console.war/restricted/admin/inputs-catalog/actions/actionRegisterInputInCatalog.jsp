<%@ page import="com.ads.agropay.console.services.ConsoleApplicationCore" %>
<%@ page import="com.ads.agropay.persistence.rest.resources.InputsResource" %>
<%@ page import="com.ads.agropay.persistence.security.views.User" %>
<%@ page import="com.ads.agropay.persistence.views.Input" %>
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
        InputsResource inputsResource = ConsoleApplicationCore.getInstance().getInputsResource();
        String productId = request.getParameter("productId");
        String inputDistributor = request.getParameter("inputDistributor");
        Double catalogPrice = Double.valueOf(request.getParameter("catalogPrice"));
        Input input = inputsResource.getById(Long.valueOf(productId)).getPayload();

        InputCatalog inputCatalog = new InputCatalog();
        inputCatalog.setInputId(input.getInputId());
        inputCatalog.setDistributorId(Long.valueOf(inputDistributor));
        inputCatalog.setCreatedBy(currentUser.getUserId());
        inputCatalog.setCatalogPrice(catalogPrice);
        inputCatalog.setActive(true);

        RestResponse<Long> restResponse = inputsResource.createInputCatalog(inputCatalog);
        if (restResponse.isSuccess()) {
            output = "0|" + restResponse.getMessage();
        }else{
            output = "1|"+restResponse.getMessage();
        }
    } catch (Exception ex) {
        ex.printStackTrace();
        output = "-1|"+ex.getMessage();
    }
    out.print(output);
%>
