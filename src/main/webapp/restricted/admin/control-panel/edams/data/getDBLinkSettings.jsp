<%--
  Created by IntelliJ IDEA.
  User: david.mulenga
  Date: Jul 20, 2010
  Time: 1:01:41 PM
  To change this template use File | Settings | File Templates.
--%>
<%@ page import="com.mps.util.io.XMLValueReader" %>
<%@ page import="java.util.ArrayList" %>
<%@ taglib prefix="util" uri="mps-util" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="sql" uri="http://java.sun.com/jsp/jstl/sql" %>

<%
	//read the file mps-lwsc-edams-ds.xml in the app server deployment directory
	//C:\jboss-5.0.1\server\all\deploy
	boolean settingsFound = false;
	String serverDir =  System.getProperty("jboss.server.home.dir");
	String fileLocation = serverDir+"/deploy/mps-lwsc-edams-ds.xml";
	String channelName = "Defined EDAMS Database";
	String serviceURL = "";
	String userName = "";

	ArrayList<String> values = XMLValueReader.readTagValue(fileLocation,"local-tx-datasource","connection-url");

	for (String value : values) {
		serviceURL = value;
	}
	values = XMLValueReader.readTagValue(fileLocation,"local-tx-datasource","user-name");
	for (String value : values) {
		userName = value;
	}

	String[] parts = serviceURL.split("//");
	if(parts!=null && parts.length>1){
		if(parts[1]!=null){
			serviceURL = parts[1];
			settingsFound = true;
		}
	}


	if(settingsFound){

	out.println("<rows>");
				out.println("<row id='"+serviceURL+"'>");
				out.println("<cell>");
				out.println("<![CDATA[<b>"+ channelName +
                            "</b></br> &nbsp; >URL:&nbsp;"+ serviceURL +
                            "</br> &nbsp; >User name:&nbsp;"+userName +"]]>");
					out.println("</cell>");
					out.println("</row>");

		}else{
		        out.println("<row id='0'>");
				out.println("<cell>");
				out.println("<![CDATA[<center>&nbsp;<i>No EDAMS Connections found.</i></center>]]>");
				out.println("</cell>");
				out.println("</row>");
		}
	out.println("</rows>");
%>
