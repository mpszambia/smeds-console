<%@ page import="com.ads.agropay.console.services.ConsoleApplicationCore" %>
<%@ page import="com.ads.agropay.console.tags.util.StringCaseTag" %>
<%@ page import="com.ads.agropay.persistence.rest.resources.InputsResource" %>
<%@ page import="com.ads.agropay.persistence.security.views.User" %>
<%@ page import="com.ads.agropay.persistence.views.Input" %>
<%@ page import="com.ads.agropay.persistence.views.InputSupplier" %>
<%@ page import="com.ads.agropay.persistence.views.InputsSuppliers" %>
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
        input.setInputTypeId(inputType);
        input.setInputName(inputName);
        input.setInputSupplierId(inputOwner);
        input.setCreatedBy(currentUser.getUserId());
        input.setActive(true);
        input.setInputDescription(inputDescription);
        input.setUnitPrice(unitPrice);
        input.setInCatalog(false);
        String message  = "";
        RestResponse<Long> restResponse = inputsResource.create(input);
        if (restResponse.isSuccess()) {
            message = restResponse.getMessage();
            InputsSuppliers inputSupplier = new InputsSuppliers();
            inputSupplier.setActive(true);
            inputSupplier.setInputId(restResponse.getPayload());
            inputSupplier.setSupplierId(inputOwner);
            restResponse = inputsResource.createInputSupplier(inputSupplier);
            if(restResponse.isSuccess()) {
                output = "0|" + message;
            }else{
                output = "1|"+restResponse.getMessage();
            }
        }else{
            output = "1|"+restResponse.getMessage();
        }
    } catch (Exception ex) {
        ex.printStackTrace();
        output = "-1|"+ex.getMessage();
    }
    out.print(output);
%>
