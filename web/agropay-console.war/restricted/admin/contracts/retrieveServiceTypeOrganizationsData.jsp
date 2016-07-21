<%@ page import="com.ads.agropay.console.services.ConsoleApplicationCore" %>
<%@ page import="com.ads.agropay.persistence.rest.resources.OrganizationResource" %>
<%@ page import="com.ads.agropay.persistence.views.Organization" %>
<%@ page import="com.ads.agropay.persistence.views.enums.OrganizationServiceType" %>
<%@ page import="com.ads.agropay.persistence.views.enums.OrganizationType"%><%@ page import="com.google.gson.Gson"%><%@ page import="java.util.*"%>
<%--
  Created by IntelliJ IDEA.
  User: marcus
  Date: 18/07/2016
  Time: 9:09 PM
  To change this template use File | Settings | File Templates.
--%>
<%@ page contentType="application/json;charset=UTF-8" language="java" %>
<%
  String output = "-4|Unknown error.";

  try {
    OrganizationResource organizationResource  = ConsoleApplicationCore.getInstance().getOrganizationResource();
    OrganizationServiceType serviceType = OrganizationServiceType.resolve(request.getParameter("serviceType"));
    OrganizationType organizationType = OrganizationType.fromServiceType(serviceType);
    List<Organization> organizations = organizationResource.getAllOrganizationsOfType(organizationType.getType()).getPayload().getValues();
    Collections.sort(organizations);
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
