<%@ page import="com.ads.agropay.console.services.ConsoleApplicationCore" %>
<%@ page import="com.ads.agropay.persistence.rest.resources.ContractResource" %>
<%@ page import="com.ads.agropay.persistence.views.Contract" %>
<%@ page import="com.ads.agropay.persistence.views.RestResponse" %>
<%@ page import="com.ads.agropay.persistence.views.enums.ServicesType" %>
<%@ page contentType="text/html" %>
<%

    String html = "0|";
    try {
        String productType = request.getParameter("productType");
        Long commodityCatalogId = Long.valueOf(request.getParameter("commodityCatalogId"));
        Long contractorId = Long.valueOf(request.getParameter("contractorId"));
        Long clientId = Long.valueOf(request.getParameter("clientId"));
        Long productId = Long.valueOf(request.getParameter("productId"));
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

        RestResponse<Contract> restResponse = ConsoleApplicationCore.getInstance().getBusinessResource().registerContract(contractorId,clientId,productType,productId,contractDescription,contractType,contractVolume,unitPrice,transactionType,effectiveDate,duration,isSyndicated,uom,createdBy);
        if(restResponse.isSuccess()){
            Contract contract = restResponse.getPayload();
            if(contract.getContractType()== ServicesType.COMMODITY_SUPPLY || contract.getContractType()==ServicesType.PURCHASING) {
                ContractResource contractResource = ConsoleApplicationCore.getInstance().getContractResource();
                RestResponse<Long> longResponse = contractResource.registerContractCommodity(commodityCatalogId, contract.getContractId());
            }
        }
        html = html+restResponse.getMessage();
    } catch (Exception ex) {
        ex.printStackTrace();
        html = "-1|"+ex.getMessage();
    } finally{
        out.write(html);
    }

%>
