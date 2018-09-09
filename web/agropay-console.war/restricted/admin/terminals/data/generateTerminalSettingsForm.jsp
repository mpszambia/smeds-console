<%--
  Created by IntelliJ IDEA.
  User: david.mulenga
  Date: Jul 20, 2010
  Time: 1:01:41 PM
  To change this template use File | Settings | File Templates.
--%>

<%@ page import="com.ads.agropay.console.services.ConsoleApplicationCore" %>
<%@ page import="com.ads.agropay.persistence.rest.resources.TerminalResource" %>
<%@ page import="com.ads.agropay.persistence.views.Terminal" %>
<%@ page import="com.ads.agropay.persistence.views.TerminalConfiguration" %>
<%@ page import="com.ads.agropay.persistence.views.TerminalConfigurationType" %>
<%@ page import="com.ads.agropay.persistence.views.TerminalConfigurationXRef" %>
<%@ page import="java.util.ArrayList" %>
<%@ page import="java.util.List" %>
<%@ taglib prefix="util" uri="mps-util" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="sql" uri="http://java.sun.com/jsp/jstl/sql" %>

<%

    // set content type and xml tag
    response.setContentType("text/xml");
    response.addHeader("Expires", "-1");
    response.addHeader("Pragma", "no-cache");
    // define variables from incoming values
    TerminalResource terminalResource = ConsoleApplicationCore.getInstance().getTerminalResource();
    Terminal terminal = (Terminal) session.getAttribute(Terminal.class.getName());
    List<TerminalConfiguration> currentTerminalConfigurations = new ArrayList<>();
    List<Long> currentTerminalConfigurationTypes = new ArrayList<>();



    List<TerminalConfigurationType> terminalConfigurationTypes = terminalResource.getAllTerminalConfigurationTypes().getPayload().getValues();
    List<TerminalConfigurationXRef> configurationXRefs = terminal.getTerminalConfigurationXRefs();
    if(configurationXRefs!=null && configurationXRefs.size()>0) {
        for (TerminalConfigurationXRef configurationXRef : configurationXRefs) {
            currentTerminalConfigurations.add(configurationXRef.getTerminalConfiguration());
            currentTerminalConfigurationTypes.add(configurationXRef.getTerminalConfiguration().getConfigTypeId());
        }
    }else{
        TerminalConfigurationXRef terminalConfigurationXRef = new TerminalConfigurationXRef();
        terminalConfigurationXRef.setSettingId(1);//default
        terminalConfigurationXRef.setTerminalId(terminal.getTerminalId());//default
        terminalResource.setTerminalConfiguration(terminalConfigurationXRef);
    }

    List<TerminalConfiguration> typeConfigurations = null;
    boolean checked = false;
    try {
        out.println("<items>");
        /*Start the terminalConfigurationTypes here*/
        for (TerminalConfigurationType terminalConfigurationType : terminalConfigurationTypes) {
            if (terminalConfigurationType.isActive()) {
                checked = false;
                if(currentTerminalConfigurationTypes.contains(terminalConfigurationType.getTypeId())){
                    checked = true;
                }
                out.println("<item type=\"block\" inputWidth=\"200\" >");
                out.println("<item type=\"checkbox\" name=\"" + terminalConfigurationType.getTypeId() + "\" labelWidth=\"auto\" position=\"label-right\" checked=\"" + checked + "\" label=\"" + terminalConfigurationType.getTypeName() + "\" >");
                typeConfigurations = terminalConfigurationType.getTerminalConfigurations();
                int rows = 0;
                //now get the ones for this type
                for (TerminalConfiguration typeConfiguration : typeConfigurations) {
                    if (typeConfiguration.isActive()) {
                        checked = false;
                        if(currentTerminalConfigurations.contains(typeConfiguration)){
                            checked = true;
                        }
                        out.println("<item type=\"checkbox\" checked=\"" + checked + "\" name=\"configId_" + typeConfiguration.getConfigId()+"\" position=\"label-right\" labelWidth=\"auto\" label=\"  " + typeConfiguration.getConfigName() + "\"/>");
                        rows++;
                    }
                }
            }
            out.println("</item>");
            out.println("</item>");
            /*New column*/
            out.println("<item type=\"newcolumn\" />");
        }
        out.write("</items>");
    } catch (Exception ex) {
        ex.printStackTrace();
    }
%>
