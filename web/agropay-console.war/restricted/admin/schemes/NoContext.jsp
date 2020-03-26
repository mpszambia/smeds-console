<%@ page contentType="text/html" %>

<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>


<head>
    <title>No Context</title>
    <link rel=stylesheet href="<c:url value="/css/applicationStyle.css"/>" type="text/css">
    <script language="javascript" src="<c:url value="/javascript/ToolsGlobalInclude.js"/>"></script>
    <script language="javascript" src="<c:url value="/javascript/ToolBarButtons.js"/>"></script>
    <script src="https://cdn.neo4jlabs.com/neovis.js/v1.4.0/neovis.js"></script>
    <%--<script src="https://rawgit.com/neo4j-contrib/neovis.js/master/dist/neovis.js"></script>--%>

    <style>

        html, body {
            font: 16pt arial;
        }

        #viz {
            width: 900px;
            height: 700px;
            border: 1px solid lightgray;
            font: 22pt arial;
        }

    </style>

</head>
<c:url var="iconBase" value="/images"/>
<body onload="draw()">
<div id="viz"></div>
<br>
<script type="text/javascript">

    var viz;

    function draw() {
        var config = {
            container_id: "viz",
            server_url: "bolt://localhost:7687",
            server_user: "neo4j",
            server_password: "123456",
            labels: {
                "Scheme": {
                    "caption": "schemeName",
                    "size": "schemeId",
                    "schemeType": "schemeType",
                    "title_properties": [
                        "schemeName",
                        "schemeId"
                    ]
                }
            },
            relationships: {
                "INTERACTS": {
                    "thickness": "schemeId",
                    "caption": false
                }
            },
            initial_cypher: "MATCH (n:Scheme) RETURN n LIMIT 25"
        };

        viz = new NeoVis.default(config);
        viz.render();
    }
</script>
</body>
