<%@ page import="com.ads.agropay.console.services.ConsoleApplicationCore" %>
<%@ page import="com.ads.agropay.persistence.views.Organization" %>
<%@ page import="com.ads.agropay.persistence.views.Scheme" %>
<%@ page import="com.ads.agropay.persistence.views.enums.OrganizationType" %>
<%@ page import="javax.json.Json" %>
<%@ page import="javax.json.stream.JsonGenerator" %>
<%@ page import="javax.json.stream.JsonGeneratorFactory" %>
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
        Long schemeId = Long.valueOf(request.getParameter("schemeId"));
        Scheme scheme = ConsoleApplicationCore.getInstance().getSchemeResource().getById(schemeId).getPayload();
        final List<Organization> organizations = scheme.getSchemeParticipants();
        System.out.println("organizations.size() = " + organizations.size());
        List<OrganizationType> types = new ArrayList<OrganizationType>();
        Collections.addAll(types, OrganizationType.values());
        Map<String, Object> properties = new HashMap<String, Object>(1);
        properties.put(JsonGenerator.PRETTY_PRINTING, true);
        JsonGeneratorFactory factory = Json.createGeneratorFactory(properties);
        JsonGenerator generator = factory.createGenerator(out);
        generator.writeStartObject()
                .write("name", scheme.getSchemeName())
                .writeStartArray("children");
        /*begin adding the organization types here*/
        for (OrganizationType organizationType : types) {
            //open the type object
            generator.writeStartObject()
                    .write("name", organizationType.getName()+"s")
                    .writeStartArray("children");
            //now add its children
            for (Organization organization : organizations) {
                if (organization.getOrganizationType() == organizationType) {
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
        System.out.println("schemeId = " + schemeId);
        generator.close();

    }catch(Throwable throwable){
        throwable.printStackTrace();
    }
%>
