<%@ page import="com.ads.agropay.console.services.ConsoleApplicationCore" %>
<%@ page import="com.ads.agropay.persistence.rest.resources.ContractResource" %>
<%@ page import="com.ads.agropay.persistence.views.AgroDealer" %>
<%@ page import="com.ads.agropay.persistence.views.Contract" %>
<%@ page import="com.ads.agropay.persistence.views.Organization" %>
<%@ page import="com.ads.agropay.persistence.views.enums.OrganizationType" %>
<%@ page import="jakarta.json.Json" %>
<%@ page import="jakarta.json.stream.JsonGenerator" %>
<%@ page import="jakarta.json.stream.JsonGeneratorFactory" %>
<%@ page import="java.util.*" %>
<%@ page autoFlush="true" %>
<%--
  Created by IntelliJ IDEA.
  User: marcus
  Date: 07/06/2016
  Time: 11:31 PM
  To change this template use File | Settings | File Templates.
--%>

<%
    response.addHeader("Expires","-1");
    response.addHeader("Pragma","no-cache");
    response.setContentType("text/json");
    try {
        Long agroDealerId = Long.valueOf(request.getParameter("agroDealerId"));
        ContractResource contractResource = ConsoleApplicationCore.getInstance().getContractResource();
        AgroDealer agroDealer = ConsoleApplicationCore.getInstance().getAgroDealerResource().getAgroDealerById(agroDealerId).getPayload();
        List<Contract> contractList = contractResource.getAllContractsForOrganization(agroDealerId).getPayload().getValues();
        Set<Organization> organizations = new HashSet<Organization>();
        List<OrganizationType> types = new ArrayList<OrganizationType>();
        Collections.addAll(types, OrganizationType.values());
        types.remove(OrganizationType.UNKNOWN);
        types.remove(OrganizationType.GENERIC);
        for (Contract contract : contractList) {
            organizations.add(contract.getClient());
            organizations.add(contract.getContractor());
        }
        organizations.remove(agroDealer);

        Map<String, Object> properties = new HashMap<String, Object>(1);
        properties.put(JsonGenerator.PRETTY_PRINTING, true);
        JsonGeneratorFactory factory = Json.createGeneratorFactory(properties);
        JsonGenerator generator = factory.createGenerator(out);
        generator.writeStartObject()
                .write("name", agroDealer.getOrganizationName())
                .writeStartArray("children");
        /*begin adding the organization types here*/
        for (OrganizationType organizationType : types) {
            //open the type object
            generator.writeStartObject()
                    .write("name", organizationType.getName()+"s")
                    .writeStartArray("children");
            //now add its children
            for (Organization organization : organizations) {
                if (com.ads.agropay.persistence.views.enums.OrganizationType.resolve(organization.getOrganizationType()) == organizationType) {
                    generator.writeStartObject()
                            .write("name", organization.getOrganizationName())
                            .write("size", 3534)
                            .writeEnd();//close this organization
                }
            }
            generator.writeEnd()//close the children array
                    .writeEnd();//close the type object
            /*End the type*/
        }
        generator.writeEnd()//close the children array
                .writeEnd();//close the scheme object
        generator.close();

    }catch(Throwable throwable){
        throwable.printStackTrace();
    }
%>
