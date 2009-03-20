<?xml version="1.0"?>

<!-- 
   Converts an XML test case scenario to an (X)HTML file

	2009-03-20, Bart Hanssens, Fedict
	For the OASIS OIC TC
	EUPL v1.1
-->

<xsl:stylesheet version="1.0"
		xmlns:xsl="http://www.w3.org/1999/XSL/Transform"
		xmlns="http://www.w3.org/1999/xhtml">
	<xsl:strip-space elements="*"/>
	<xsl:output method="html" indent="yes" standalone="yes"/>


<xsl:template match="doctest">
	<html>
		<head>
			<title>OASIS OIC TC Test Case</title>
			<link rel="stylesheet" type="text/css" href="layout.css"/>
		</head>
		<body>
			<h1><xsl:value-of select="@name"/></h1>
			
			<h2>Contact</h2>
			<p>
			<xsl:value-of select="author"/>
			(<xsl:value-of select="author/@email"/>)
			</p>
			
			<h2>Description</h2>
			<p>
			<xsl:value-of select="description"/>
			</p>
			
			<h2>Files</h2>
			<ul>
			<xsl:for-each select="input/file">
				<li><a href="../../documents/ODF11/{@location}">
					<xsl:value-of select="@location"/></a></li>
			</xsl:for-each>
			</ul>
			
			<h2>Scenario for reading</h2>
			<h3>Reading</h3>
			<ol>
			<xsl:for-each select="scenario[@type='read']/step">
				<li><xsl:value-of select="."/></li>
			</xsl:for-each>
			</ol>
			<h3>Writing</h3>
			<ol>
			<xsl:for-each select="scenario[@type='write']/step">
				<li><xsl:value-of select="."/></li>
			</xsl:for-each>
			</ol>
			<h3>Updating</h3>
			<ol>
			<xsl:for-each select="scenario[@type='update']/step">
				<li><xsl:value-of select="."/></li>
			</xsl:for-each>
			</ol>
			
			<h2>Specification details</h2>
			<h3>ODF 1.1</h3>
			<ul>
			<xsl:for-each select="specs/docspec[@name='odf' and @version='1.1']">
				<li>Section <xsl:value-of select="@section"/>: 
					<xsl:value-of select="."/></li>
			</xsl:for-each>
			</ul>
			<h3>ODF 1.2</h3>
			<ul>
			<xsl:for-each select="specs/docspec[@name='odf' and @version='1.2']">
				<li>Section <xsl:value-of select="@section"/>: 
					<xsl:value-of select="."/></li>
			</xsl:for-each>
			</ul>
			<h3>Other</h3>
			<ul>
			<xsl:for-each select="specs/otherspec">
				<li><xsl:value-of select="@name"/>, section <xsl:value-of select="@section"/></li>
			</xsl:for-each>
			</ul>
			
			<h2>Element-attribute-value</h2>
			<xsl:for-each select="eals/@eal">
			</xsl:for-each>
			<hr/>
			2009 Copyright OASIS OIC TC
		</body>
	</html>
</xsl:template>

</xsl:stylesheet>
