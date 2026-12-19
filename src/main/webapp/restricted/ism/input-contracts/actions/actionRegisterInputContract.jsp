<%@ page import="com.ads.agropay.console.services.ConsoleApplicationCore" %>
<%@ page import="com.ads.agropay.persistence.rest.resources.ContractResource" %>
<%@ page import="com.ads.agropay.persistence.views.Contract" %>
<%@ page import="com.ads.agropay.persistence.views.RestResponse" %>
<%@ page import="com.ads.agropay.persistence.views.enums.ServicesType" %>
<%@ page contentType="text/html" %>
<%

    String html = "0|";
    String message = "";
    try {
        String productType = request.getParameter("productType");
        Long inputId = Long.valueOf(request.getParameter("inputId"));
        System.out.println("inputCatalogId = " + inputId);
        Long serviceProviderId = Long.valueOf(request.getParameter("serviceProviderId"));
        Long serviceId = Long.valueOf(request.getParameter("serviceId"));
        Long clientId = Long.valueOf(request.getParameter("clientId"));
        String contractDescription = request.getParameter("contractDescription");
        contractDescription = contractDescription.trim();
        String contractType = request.getParameter("contractType");
        Integer contractVolume = Integer.valueOf(request.getParameter("contractVolume"));
        Double unitPrice = Double.valueOf(request.getParameter("unitPrice"));
        String transactionType = request.getParameter("transactionType");
        String effectiveDate = request.getParameter("effectiveDate");
        Integer duration = Integer.valueOf(request.getParameter("duration"));
        Long createdBy = Long.valueOf(request.getParameter("createdBy"));
        Boolean isSyndicated = Boolean.valueOf(request.getParameter("isSyndicated"));
        String uom = request.getParameter("uom");

        RestResponse<Contract> restResponse = ConsoleApplicationCore.getInstance().getBusinessResource().registerContract(serviceProviderId, clientId, productType, serviceId, contractDescription, contractType, contractVolume, unitPrice, transactionType, effectiveDate, duration, isSyndicated, uom, createdBy);
        System.out.println("restResponse.toXML() = " + restResponse.toXML());
        if (restResponse.isSuccess()) {
            Contract contract = restResponse.getPayload();
            message = restResponse.getMessage();
            RestResponse<Long> longResponse = null;
            if (com.ads.agropay.persistence.views.enums.ServicesType.resolve(contract.getContractType()) == ServicesType.INPUT_SUPPLY || com.ads.agropay.persistence.views.enums.ServicesType.resolve(contract.getContractType()) == ServicesType.INPUT_DISTRIBUTION) {
                ContractResource contractResource = ConsoleApplicationCore.getInstance().getContractResource();
                longResponse = contractResource.registerContractInput(inputId, contract.getContractId());
                if (!longResponse.isSuccess()) {
                    message = longResponse.getMessage();
                }
                /*
               RestResponse<InputCatalog> catalogResponse =  ConsoleApplicationCore.getInstance().getInputsResource().getInputCatalogById(inputId);
                if(catalogResponse.isSuccess()) {
                    InputCatalog inputCatalog = catalogResponse.getPayload();
                    ContractResource contractResource = ConsoleApplicationCore.getInstance().getContractResource();
                    longResponse = contractResource.registerContractInput(inputCatalog.getInputId(), contract.getContractId());
                    if (!longResponse.isSuccess()) {
                        message = longResponse.getMessage();
                    }
                }else{
                    //we dont have the input in the catalog?
                }*/
            }
        }
        html = html + message;
    } catch (Exception ex) {
        ex.printStackTrace();
        html = "-1|" + ex.getMessage();
    } finally {
        System.out.println("html = " + html);
        out.write(html);
    }

%>
