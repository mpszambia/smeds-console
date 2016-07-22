<%@ page import="com.ads.agropay.console.services.ConsoleApplicationCore" %>
<%@ page import="com.ads.agropay.persistence.rest.resources.ContractResource" %>
<%@ page import="com.ads.agropay.persistence.views.Contract" %>
<%@ page import="com.ads.agropay.persistence.views.Organization" %>
<%@ page import="com.ads.agropay.persistence.views.enums.OrganizationType"%>
<%@ page import="com.google.gson.Gson"%><%@ page import="java.util.*"%>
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
    Long organizationId = Long.valueOf(request.getParameter("organizationId"));
    List<Contract> contractList = contractResource.getAllContractsForOrganization(organizationId).getPayload().getValues();
    Set<Organization> organizations = new HashSet<Organization>();
    Organization contractor,client = null;
    for(Contract contract: contractList){
      contractor =  contract.getContractor();
      if(contractor.getOrganizationType()==organizationType) {
        organizations.add(contractor);
      }
      client =  contract.getClient();
      if(client.getOrganizationType()==organizationType) {
        organizations.add(client);
      }
    }
    //Collections.sort(organizations);
    Map<String,String> map = null;
    List<Map> jsonData = new ArrayList<Map>();

    for(Organization organization: organizations){
      map = new HashMap<String,String>();
      map.put("id",organization.getOrganizationId().toString());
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
