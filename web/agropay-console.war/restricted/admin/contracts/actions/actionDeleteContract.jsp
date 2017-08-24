<%@ page import="com.ads.agropay.console.services.ConsoleApplicationCore" %>
<%@ page import="com.ads.agropay.persistence.rest.resources.BusinessResource" %>
<%@ page import="com.ads.agropay.persistence.rest.resources.ContractResource" %>
<%@ page import="com.ads.agropay.persistence.security.views.User" %>
<%@ page import="com.ads.agropay.persistence.views.Contract" %>
<%@ page import="com.ads.agropay.persistence.views.RestResponse" %>
<%@ page contentType="text/html" %>
<%

    String html = "0|";
    String message = "";
    User currentUser = (User) session.getAttribute(User.SessionAttributeName);
    try {
        BusinessResource businessResource = ConsoleApplicationCore.getInstance().getBusinessResource();
        ContractResource contractResource = ConsoleApplicationCore.getInstance().getContractResource();
        Long contractId = Long.valueOf(request.getParameter("contractId"));
        Contract contract = contractResource.getById(contractId).getPayload();
        RestResponse<Long> restResponse = businessResource.deRegisterContract(contract);
        if(restResponse.isSuccess()){
            message = restResponse.getMessage();
           /* RestResponse<Long> longResponse = null;
            if(contract.getContractType()== ServicesType.COMMODITY_SUPPLY || contract.getContractType()==ServicesType.COMMODITY_PURCHASING) {
                ContractResource contractResource = ConsoleApplicationCore.getInstance().getContractResource();
                longResponse = contractResource.registerContractCommodity(commodityCatalogId, contract.getContractId());
                if(!longResponse.isSuccess()){
                    message = longResponse.getMessage();
                }

            }
            if(contract.getContractType()== ServicesType.INPUT_SUPPLY || contract.getContractType()==ServicesType.INPUT_DISTRIBUTION) {
                ContractResource contractResource = ConsoleApplicationCore.getInstance().getContractResource();
                longResponse = contractResource.registerContractInput(serviceId, contract.getContractId());
                if(!longResponse.isSuccess()){
                    message = longResponse.getMessage();
                }
            }*/
        }
        html = html+message;
    } catch (Exception ex) {
        ex.printStackTrace();
        html = "-1|"+ex.getMessage();
    } finally{
        out.write(html);
    }

%>
