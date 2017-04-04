<%@ page import="com.ads.agropay.console.services.ConsoleApplicationCore" %>
<%@ page import="com.ads.agropay.console.tags.util.StringCaseTag" %>
<%@ page import="com.ads.agropay.persistence.rest.resources.InputsResource" %>
<%@ page import="com.ads.agropay.persistence.security.views.User" %>
<%@ page import="com.ads.agropay.persistence.views.Input" %>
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
        String inputName = request.getParameter("inputName");
        String inputDescription = request.getParameter("inputDescription");
        inputName = StringCaseTag.capitalizeWords(inputName);
        Long inputType = Long.valueOf(request.getParameter("inputType"));
        Long inputOwner = Long.valueOf(request.getParameter("inputOwner"));
        Double unitPrice = Double.valueOf(request.getParameter("unitPrice"));
        Input input = new Input();
        input.setInputName(inputName);
        input.setInputTypeId(inputType);
        input.setInputSupplierId(inputOwner);
        input.setCreatedBy(currentUser.getUserId());
        input.setActive(true);
        input.setInputDescription(inputDescription);
        input.setUnitPrice(unitPrice);
        input.setInCatalog(true ); //this is will make the InputManager task place this product in the catalog
        RestResponse<Long> restResponse = inputsResource.create(input);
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
