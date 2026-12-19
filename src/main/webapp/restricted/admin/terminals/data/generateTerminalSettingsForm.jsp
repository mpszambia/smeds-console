<%--
  Created by IntelliJ IDEA.
  User: david.mulenga
  Date: Jul 20, 2010
  Time: 1:01:41 PM
  To change this template use File | Settings | File Templates.
--%>

<%@ page import="com.ads.agropay.console.services.ConsoleApplicationCore" %>
<%@ page import="com.ads.agropay.persistence.rest.resources.TerminalResource" %>
<%@ page import="com.ads.agropay.persistence.views.*" %>
<%@ page import="com.ads.agropay.persistence.views.enums.ConfigurationScope" %>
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
    List<TerminalSubConfiguration> currentTerminalSubConfigurations = new ArrayList<>();
    List<TerminalTertiaryConfiguration> currentTerminalTertiaryConfigurations = new ArrayList<>();
    List<Long> currentTerminalConfigurationTypes = new ArrayList<>();
    String type = null;

    List<TerminalConfigurationType> terminalConfigurationTypes = terminalResource.getAllTerminalConfigurationTypes().getPayload().getValues();
    TerminalSubConfiguration terminalSubConfig = null;
    final List<TerminalConfigurationXRef> currentTerminalConfigurationXRefs = terminal.getTerminalConfigurationXRefs();
    if(currentTerminalConfigurationXRefs !=null && currentTerminalConfigurationXRefs.size()>0) {
        for (TerminalConfigurationXRef configurationXRef : currentTerminalConfigurationXRefs) {
            TerminalConfiguration terminalConfiguration = configurationXRef.getTerminalConfiguration();
            currentTerminalConfigurations.add(terminalConfiguration);
            currentTerminalConfigurationTypes.add(terminalConfiguration.getConfigTypeId());
            if(configurationXRef.getTerminalSubConfiguration()!=null) {
                terminalSubConfig = configurationXRef.getTerminalSubConfiguration();
                if (terminalSubConfig != null) {
                    currentTerminalSubConfigurations.add(terminalSubConfig);
                }
                if(configurationXRef.getTerminalTertiaryConfiguration()!=null){
                    //we have tertiary setting for this subconfiguration
                   TerminalTertiaryConfiguration terminalTertiaryConfiguration =  configurationXRef.getTerminalTertiaryConfiguration();
                    currentTerminalTertiaryConfigurations.add(terminalTertiaryConfiguration);
                }
            }

        }
    }else{
        TerminalConfigurationXRef terminalConfigurationXRef = new TerminalConfigurationXRef();
        terminalConfigurationXRef.setSettingId(1);//default
        terminalConfigurationXRef.setTerminalId(terminal.getTerminalId());//default
        terminalResource.setTerminalConfiguration(terminalConfigurationXRef);
    }

    List<TerminalConfiguration> typeConfigurations = null;
    List<TerminalSubConfiguration> terminalSubConfigurations = null;
    List<TerminalTertiaryConfiguration> terminalTertiaryConfigurations = null;
    boolean checked = false;
    boolean initiated = false;
    String name, value;
    int rows = 0;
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
                //now get the ones for this type
                for (TerminalConfiguration terminalConfiguration : typeConfigurations) {
                    if (terminalConfiguration.isActive()) {
                        checked = false;
                        if(currentTerminalConfigurations.contains(terminalConfiguration)){
                            checked = true;
                        }
                        out.println("<item type=\"checkbox\" checked=\"" + checked + "\" name=\" "+TerminalConfiguration.class.getName()+"_" + terminalConfiguration.getConfigId()+"\" position=\"label-right\" labelWidth=\"auto\" label=\"  " + terminalConfiguration.getConfigName() + "\"/>");
                        rows++;
                    }
                    terminalSubConfigurations = terminalConfiguration.getTerminalSubConfigurations();
                    if(terminalSubConfigurations!=null && terminalSubConfigurations.size()>0){
                        out.println("<item type=\"newcolumn\" />");
                        out.println("<item type=\"block\" inputWidth=\"200\" >");
                        for (TerminalSubConfiguration terminalSubConfiguration : terminalSubConfigurations) {
                            if (terminalSubConfiguration.isActive()) {
                                checked = false;
                                if(currentTerminalSubConfigurations.contains(terminalSubConfiguration)){
                                    checked = true;
                                }
                                out.println("<item type=\"checkbox\" checked=\"" + checked + "\" name=\" "+TerminalSubConfiguration.class.getName()+"_" +terminalConfiguration.getConfigId()+"_"+ terminalSubConfiguration.getSubConfigId()+"\" position=\"label-right\" labelWidth=\"auto\" label=\"  " + terminalSubConfiguration.getConfigName() + "\"/>");
                                rows++;
                            }
                            terminalTertiaryConfigurations = terminalSubConfiguration.getTerminalTertiaryConfigurations();
                            if(terminalTertiaryConfigurations!=null && terminalTertiaryConfigurations.size()>0){
                                out.println("<item type=\"newcolumn\" />");
                                out.println("<item type=\"block\" inputWidth=\"200\" >");
                                for (TerminalTertiaryConfiguration terminalTertiaryConfiguration : terminalTertiaryConfigurations) {
                                    if (terminalTertiaryConfiguration.isActive()) {
                                        type = terminalTertiaryConfiguration.getConfigurationScope().getType();
                                        if (type.equals(ConfigurationScope.EXCLUSIVE.getType())) {
                                            name = terminalSubConfiguration.getConfigName();
                                            value = TerminalTertiaryConfiguration.class.getName() + "_" + terminalTertiaryConfiguration.getTertiaryId() + "_" + terminalTertiaryConfiguration.getSubConfigId() + "_" + terminalSubConfiguration.getParentSettingId();
                                        } else {
                                            value = TerminalTertiaryConfiguration.class.getName() + "_" + terminalTertiaryConfiguration.getTertiaryId() + "_" + terminalTertiaryConfiguration.getSubConfigId() + "_" + terminalSubConfiguration.getParentSettingId();
                                            name = value;
                                        }
                                        type = type.toLowerCase();
                                        checked = false;
                                        if(currentTerminalTertiaryConfigurations.contains(terminalTertiaryConfiguration)){
                                            checked = true;
                                        }
                                        //out.println("<item type=\"" + type + "\" checked=\"" + checked + "\" name=\"" + name + "\" value=\" " + value + "\" position=\"label-right\" labelWidth=\"auto\" label=\" " + terminalTertiaryConfiguration.getConfigName() + "\"/>");
                                        out.println("<item type=\""+type+"\" checked=\"" + checked + "\" name=\" "+TerminalTertiaryConfiguration.class.getName()+"_" +terminalTertiaryConfiguration.getTertiaryId()+"_"+terminalTertiaryConfiguration.getSubConfigId()+"_"+terminalSubConfiguration.getParentSettingId()+"\" position=\"label-right\" labelWidth=\"auto\" label=\"  " + terminalTertiaryConfiguration.getConfigName() + "\"/>");
                                        rows++;
                                    }
                                }
                                out.println("</item>");
                            }
                        }
                        out.println("</item>");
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
