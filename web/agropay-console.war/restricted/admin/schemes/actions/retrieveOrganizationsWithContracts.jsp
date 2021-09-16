<%@ page import="com.ads.agropay.console.services.ConsoleApplicationCore" %>
<%@ page import="com.ads.agropay.persistence.rest.resources.ContractResource" %>
<%@ page import="com.ads.agropay.persistence.views.Contract" %>
<%@ page import="com.ads.agropay.persistence.views.DataTransferList" %>
<%@ page import="com.ads.agropay.persistence.views.Organization"%>
<%@ page import="com.ads.agropay.persistence.views.RestResponse"%><%@ page import="com.ads.agropay.persistence.views.enums.OrganizationType"%>
<%@ page import="com.ads.agropay.persistence.views.enums.SchemeParticipationType" %>
<%@ page import="com.google.gson.Gson" %>
<%@ page import="java.util.*" %>
<%--
  Created by IntelliJ IDEA.
  User: marcus
  Date: 18/07/2016
  Time: 9:09 PM
  To change this template use File | Settings | File Templates.
--%>
<%@ page contentType="text/json" %>
<%
  String output = "-4|Unknown error.";

  try {


    ContractResource contractResource  = ConsoleApplicationCore.getInstance().getContractResource();
    OrganizationType organizationType = OrganizationType.resolve(request.getParameter("organizationType"));
    Long schemeOwnerId = Long.valueOf(request.getParameter("schemeOwnerId"));
    Long schemeId = Long.valueOf(request.getParameter("schemeId"));
    boolean global = Boolean.parseBoolean(request.getParameter("global"));
    SchemeParticipationType roleType = SchemeParticipationType.resolve(request.getParameter("roleType"));
    Map<Long,Organization> organizations = new HashMap<Long,Organization>();
    Organization contractor = null;
    Organization client = null;
    List<Contract> contractList = new ArrayList<>();
    RestResponse<DataTransferList<Contract>> restResponse = null;
    DataTransferList<Contract> dataTransferList = null;
    Contract contract = null;

    if (roleType == SchemeParticipationType.SUPPLIER) {
      if(global){
        restResponse = contractResource.getClientContractsNotOnScheme((long) 0, schemeId);
        if(restResponse.isSuccess()) {
          dataTransferList = restResponse.getPayload();
          String type = dataTransferList.getListType();
          contractList = dataTransferList.getValues();
          Object object = contractList.get(0);
        }
      }else {
        //here, the organization running the scheme is a client on this contract, like an input supplier
        restResponse = contractResource.getClientContractsNotOnScheme(schemeOwnerId, schemeId);
        if(restResponse.isSuccess()) {
          dataTransferList = restResponse.getPayload();
          String type = dataTransferList.getListType();
          contractList = dataTransferList.getValues();
          Object object = contractList.get(0);
        }
      }
      for (Object object : contractList) {
        if (object instanceof Contract) {
          contract = (Contract) object;
          contractor = contract.getContractor();
          if (contractor.getOrganizationType() == organizationType) {
            organizations.put(contractor.getOrganizationId(), contractor);
          }
        }
      }
    } else if (roleType == SchemeParticipationType.BUYER) {
      if(global) {
        //here, the organization running the scheme is a service provider on this contract, like a parmalat
        restResponse = contractResource.getProviderContractsNotOnScheme((long)0, schemeId);
        if(restResponse.isSuccess()) {
          dataTransferList = restResponse.getPayload();
          String type = dataTransferList.getListType();
          contractList = dataTransferList.getValues();
          Object object = contractList.get(0);
        }
      }else{
        restResponse = contractResource.getProviderContractsNotOnScheme(schemeOwnerId, schemeId);
        if(restResponse.isSuccess()) {
          dataTransferList = restResponse.getPayload();
          String type = dataTransferList.getListType();
          contractList = dataTransferList.getValues();
          Object object = contractList.get(0);

        }
      }
      for (Object object : contractList) {
        if (object instanceof Contract) {
          contract = (Contract) object;
          client = contract.getClient();
          if (client.getOrganizationType() == organizationType) {
            organizations.put(client.getOrganizationId(), client);
          }
        }
      }
    }

    //Collections.sort(organizations);
    Map<String,String> map = null;
    List<Map> jsonData = new ArrayList<Map>();
    Long id = null;
    Collection<Organization> values = organizations.values();
    for(Organization organization: values){
      map = new HashMap<String,String>();
      id = organization.getOrganizationId();
      map.put("id",id.toString());
      map.put("name",organization.getOrganizationName());
      jsonData.add(map);
    }
    output = new Gson().toJson(jsonData);
    output= "0|"+output;

  }catch (Exception ex) {
    output = "-4|Internal server error. "+ex.getMessage()+".";
    ex.printStackTrace();
  }
  out.print(output);
%>
