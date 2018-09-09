<%@ page import="com.ads.agropay.console.services.ConsoleApplicationCore" %>
<%@ page import="com.ads.agropay.persistence.rest.resources.ContractResource" %>
<%@ page import="com.ads.agropay.persistence.views.Contract" %>
<%@ page import="com.ads.agropay.persistence.views.RestResponse" %>
<%@ page contentType="text/html" %>
<%

    String html = "0|";
    String message = "";
    try {
        ContractResource contractResource = ConsoleApplicationCore.getInstance().getContractResource();
        Long contractId = Long.valueOf(request.getParameter("contractId"));
        Contract contract = contractResource.getById(contractId).getPayload();
        contract.setActive(false);
        RestResponse<Long> restResponse = contractResource.update(contract);
        if (restResponse.isSuccess()) {
            message = restResponse.getMessage();

        }
        html = html + message;
    } catch (Exception ex) {
        ex.printStackTrace();
        html = "-1|" + ex.getMessage();
    } finally {
        out.write(html);
    }

%>
