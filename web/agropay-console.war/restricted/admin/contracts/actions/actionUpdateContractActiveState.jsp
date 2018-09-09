<%@ page import="com.ads.agropay.console.services.ConsoleApplicationCore" %>
<%@ page import="com.ads.agropay.persistence.rest.resources.ContractResource" %>
<%@ page import="com.ads.agropay.persistence.views.Contract" %>
<%@ page import="com.ads.agropay.persistence.views.RestResponse" %>
<%@ page contentType="text/html" %>
<%

    String html = "0|";
    String message = "";
    Contract contract = null;
    try {
        ContractResource contractResource = ConsoleApplicationCore.getInstance().getContractResource();
        contract = (Contract) session.getAttribute(Contract.class.getName());
        boolean active = contract.isActive();
        System.out.println("Contract active ==> " + active);
        contract.setActive(!active);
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

    System.out.println("html ==> " + html);

%>
