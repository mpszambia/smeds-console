<%@ page import="com.ads.agropay.console.services.ConsoleApplicationCore" %>
<%@ page import="com.ads.agropay.console.tags.util.StringCaseTag" %>
<%@ page import="com.ads.agropay.persistence.rest.resources.InputsResource" %>
<%@ page import="com.ads.agropay.persistence.security.views.User" %>
<%@ page import="com.ads.agropay.persistence.views.Input" %>
<%@ page import="com.ads.agropay.persistence.views.RestResponse" %>
<%@ page import="com.ads.agropay.persistence.views.enums.ServicesTypeUOM" %>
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
        Boolean create;
        create = Boolean.valueOf(request.getParameter("create"));
        RestResponse<Long> restResponse = null;
        Input input = new Input();
        String message = "";
        if(create) {
            String inputName = request.getParameter("inputName");
            String inputDescription = request.getParameter("inputDescription");
            inputName = StringCaseTag.capitalizeWords(inputName);
            Long inputType = Long.valueOf(request.getParameter("inputType"));
            Long inputOwner = Long.valueOf(request.getParameter("inputOwner"));
            Double unitPrice = Double.valueOf(request.getParameter("unitPrice"));

            input.setInputTypeId(inputType);
            input.setProductId(inputType);
            input.setInputName(inputName);
            input.setInputSupplierId(inputOwner);
            input.setCreatedBy(currentUser.getUserId());
            input.setActive(true);
            input.setUom(ServicesTypeUOM.UNIT);
            input.setInputDescription(inputDescription);
            input.setUnitPrice(unitPrice);

            restResponse = inputsResource.create(input);
            if (restResponse.isSuccess()) {
                message = restResponse.getMessage();
                output = "0|" + message;

            }else{
                output = "1|"+restResponse.getMessage();
            }
        }else{
            Double price = Double.valueOf(request.getParameter("price"));
            String code = request.getParameter("code");
            Long type = Long.valueOf(request.getParameter("type"));
            String description = request.getParameter("description");

            input = (Input) session.getAttribute(Input.class.getName());
            input.setInputDescription(description);
            input.setInputTypeId(type);
            input.setUnitPrice(price);
            input.setVendorProductId(code);
            RestResponse<Input> updateResponse  = inputsResource.updateInput(input);
            if (updateResponse.isSuccess()) {
                message = updateResponse.getMessage();
                output = "0|" + message;

            }else{
                output = "1|"+updateResponse.getMessage();
            }
        }

    } catch (Exception ex) {
        ex.printStackTrace();
        output = "-1|"+ex.getMessage();
    }
    out.print(output);
%>
