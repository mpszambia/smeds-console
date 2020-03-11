<%@ page import="com.ads.agropay.console.services.ConsoleApplicationCore" %>
<%@ page import="com.ads.agropay.persistence.rest.resources.ContractResource" %>
<%@ page import="com.ads.agropay.persistence.views.Contract" %>
<%@ page import="com.google.gson.Gson" %>
<%@ page import="java.util.*" %>
<%@ page contentType="text/json" %>
<%
    String output = "-4|Unknown error.";

    try {
        ContractResource contractResource = ConsoleApplicationCore.getInstance().getContractResource();
        Boolean global = Boolean.valueOf(request.getParameter("global"));
        Long providerId = Long.valueOf(request.getParameter("providerId"));
        Long schemeOwnerId = Long.valueOf(request.getParameter("schemeOwnerId"));
        Long schemeId = Long.valueOf(request.getParameter("schemeId"));
        Map<Long, Contract> targetContracts = new HashMap<Long, Contract>();
        if (global) {

            List<Contract> providerContracts = contractResource.getAllContractsNotOnScheme(providerId, (long) 0, schemeId).getPayload().getValues();
            for (Contract providerContract : providerContracts) {
                targetContracts.put(providerContract.getContractId(), providerContract);
            }
            List<Contract> recipientContracts = contractResource.getAllContractsNotOnScheme((long) 0, providerId, schemeId).getPayload().getValues();
            for (Contract recipientContract : recipientContracts) {
                targetContracts.put(recipientContract.getContractId(), recipientContract);
            }


        } else {

            List<Contract> providerContracts = contractResource.getAllContractsNotOnScheme(providerId, schemeOwnerId, schemeId).getPayload().getValues();
            for (Contract providerContract : providerContracts) {
                targetContracts.put(providerContract.getContractId(), providerContract);
            }
            List<Contract> recipientContracts = contractResource.getAllContractsNotOnScheme(schemeOwnerId, providerId, schemeId).getPayload().getValues();
            for (Contract recipientContract : recipientContracts) {
                targetContracts.put(recipientContract.getContractId(), recipientContract);
            }
        }

        Map<String, String> map = null;
        List<Map> jsonData = new ArrayList<Map>();
        Collection<Contract> values = targetContracts.values();
        String name = null;
        for (Contract contract : values) {
            map = new HashMap<String, String>();
            map.put("id", contract.getContractId().toString());
            name = contract.getContractNumber() + "~" + contract.getClient().getOrganizationCode() + "~" + contract.getContractor().getOrganizationCode();
            System.out.println("name ==> " + name);
            map.put("name", name);
            jsonData.add(map);
        }

        output = new Gson().toJson(jsonData);
        output = "0|" + output;

    } catch (Exception ex) {
        output = "-4|Internal server error. " + ex.getMessage() + ".";
        ex.printStackTrace();
    }
    System.out.println("output = " + output);
    out.print(output);
%>