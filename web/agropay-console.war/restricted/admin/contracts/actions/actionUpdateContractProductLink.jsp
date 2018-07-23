<%@ page import="com.ads.agropay.console.services.ConsoleApplicationCore" %>
<%@ page import="com.ads.agropay.persistence.rest.resources.ContractResource" %>
<%@ page import="com.ads.agropay.persistence.security.views.User" %>
<%@ page import="com.ads.agropay.persistence.views.Contract" %>
<%@ page import="com.ads.agropay.persistence.views.RestResponse" %>
<%@ page import="com.ads.agropay.persistence.views.enums.CommissionType" %>
<%@ page import="com.ads.agropay.persistence.views.enums.ProductType" %>
<%--
 Created by IntelliJ IDEA.
 User: marcus.achiume
 Date: Oct 2, 2012
 Time: 2:19:41 PM
 To change this template use File | Settings | File Templates.
--%>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="util" uri="mps-util" %>
<util:noCache/>
<%
    String output = "-4|Unknown error.";

    User currentUser = (User) session.getAttribute(User.SessionAttributeName);
    Contract contract = (Contract) session.getAttribute(Contract.class.getName());
    ContractResource contractResource = ConsoleApplicationCore.getInstance().getContractResource();
    Long productId = Long.valueOf(request.getParameter("productId"));
    Double commissionValue = Double.valueOf(0);
    Double inputPrice = Double.valueOf(0);
    CommissionType commissionType = CommissionType.FIXED;
    ProductType productType = contract.getProductType();
    System.out.println("productType.getType() ==> " + productType.getType());
    try {
        Boolean state = Boolean.valueOf(request.getParameter("state"));

        if(state) {
            //create a new entry
            RestResponse<Long> restResponse = new RestResponse<>();
            if(productType==ProductType.FINANCIAL_PRODUCT || productType==ProductType.SERVICE) {
                restResponse = contractResource.registerContractFinancialProduct(productId, contract.getContractId(), currentUser.getUserId());
            }else if(productType==ProductType.INPUT){
                restResponse = contractResource.registerContractInput(productId,inputPrice ,commissionValue,commissionType.getType(), contract.getContractId(), currentUser.getUserId());
            }else if(productType==ProductType.COMMODITY){
                restResponse = contractResource.registerContractCommodity(productId, contract.getContractId(), currentUser.getUserId());
            }

            if(restResponse.isSuccess()) {
                output = "0|Success";
            }else{
                //some disaster at the db end
                output = "-4|Internal server error. "+restResponse.getMessage()+".";
            }

        }else{
           //a delete because user unchecked the box
            RestResponse<String> restResponse = new RestResponse<>();

            if(productType==ProductType.FINANCIAL_PRODUCT || productType==ProductType.SERVICE) {
                restResponse = contractResource.deRegisterContractFinancialProduct(productId, contract.getContractId());
            }else if(productType==ProductType.INPUT){
                restResponse = contractResource.deRegisterContractInput(productId, contract.getContractId());
            }else if(productType==ProductType.COMMODITY){
                restResponse = contractResource.deRegisterContractCommodity(productId, contract.getContractId());
            }
            if(restResponse.isSuccess()) {
                output = "0|Success";
            }else{
                //some disaster at the db end
                output = "-4|Internal server error. "+restResponse.getMessage()+".";
            }
        }
    }catch (Exception ex) {
        output = "-4|Internal server error. "+ex.getMessage()+".";
        ex.printStackTrace();
    }
    System.out.println("output ==> " + output);
    out.print(output);

%>