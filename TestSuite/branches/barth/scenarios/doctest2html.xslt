<?xml version="1.0"?>

<!-- 
   Converts an XML test case scenario to an (X)HTML file

	2009-03-25, Bart Hanssens, Fedict
	For the OASIS OIC TC
	EUPL v1.1
-->

<xsl:stylesheet version="1.0"
		xmlns:xsl="http://www.w3.org/1999/XSL/Transform"
		xmlns="http://www.w3.org/1999/xhtml">
	<xsl:strip-space elements="*"/>
	<xsl:output method="xml" indent="yes" standalone="yes"/>

	
<!-- step-by-step scenario -->
<xsl:template name="scenario">
	<xsl:param name="title"/>
	<xsl:param name="steps"/>
	
	<h3><xsl:value-of select="$title"/></h3>
	<ol>
	<xsl:for-each select="$steps/step">
		<li><xsl:value-of select="."/></li>
	</xsl:for-each>
	</ol>	
</xsl:template>

<xsl:variable name="odf11">
	<xsl:text>http://docs.oasis-open.org/office/v1.1/OS/OpenDocument-v1.1-html/OpenDocument-v1.1.html</xsl:text>
</xsl:variable>

<!-- details per spec -->
<xsl:template name="odfspecdetails">
	<xsl:param name="version"/>
	<xsl:param name="sections"/>
	
	<h3>ODF <xsl:value-of select="$version"/></h3>
	<ul>
	<xsl:for-each select="$sections">
		<li>
			<xsl:choose>
				<xsl:when test="$version='1.1'">
					Section
					<a href="{$odf11}#outline:{@section}.{.}">
						<xsl:value-of select="@section"/>
					</a>
					:
				</xsl:when>
				<xsl:otherwise>
					Section <xsl:value-of select="@section"/>:
				</xsl:otherwise>
			</xsl:choose>
			<xsl:value-of select="."/>
		</li>
	</xsl:for-each>
	</ul>
</xsl:template>


<!-- "main" -->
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
			<xsl:value-of select="author"/> (<xsl:value-of select="author/@email"/>)
			</p>
			
			<h2>Description</h2>
			<p>
			<xsl:value-of select="description"/>
			</p>
			
			<h2>Files</h2>
			<table>
			<tr><th>ODF 1.1</th><th>ODF 1.2</th></tr>
			<xsl:for-each select="input/file">
				<tr>
				<td><a href="../../documents/ODF11/{@location}">
					<xsl:value-of select="@location"/></a></td>
				<td><a href="../../documents/ODF12/{@location}">
					<xsl:value-of select="@location"/></a></td>	
				</tr>
			</xsl:for-each>
			</table>
			
			<h2>Scenarios</h2>
			<xsl:call-template name="scenario">
				<xsl:with-param name="title">Reading</xsl:with-param>
				<xsl:with-param name="steps" select="scenario[@type='read']"/>
			</xsl:call-template>
			
			<xsl:call-template name="scenario">
				<xsl:with-param name="title">Writing</xsl:with-param>
				<xsl:with-param name="steps" select="scenario[@type='write']"/>
			</xsl:call-template>
			
			<xsl:call-template name="scenario">
				<xsl:with-param name="title">Updating</xsl:with-param>
				<xsl:with-param name="steps" select="scenario[@type='update']"/>
			</xsl:call-template>

			
			<h2>Specification details</h2>
			<xsl:call-template name="odfspecdetails">
				<xsl:with-param name="version">1.1</xsl:with-param>
				<xsl:with-param name="sections" select="specs/docspec[@name='odf' and @version='1.1']"/>
			</xsl:call-template>
			
			<xsl:call-template name="odfspecdetails">
				<xsl:with-param name="version">1.2</xsl:with-param>
				<xsl:with-param name="sections" select="specs/docspec[@name='odf' and @version='1.2']"/>
			</xsl:call-template>
			
			
			<h3>Other</h3>
			<ul>
			<xsl:for-each select="specs/otherspec">
				<li><xsl:value-of select="@name"/>, 
					<xsl:value-of select="@version"/>, 
					<xsl:value-of select="@section"/></li>
			</xsl:for-each>
			</ul>
			
			<!-- TODO
			<h2>Element-attribute-value</h2>
			<table>
			<tr><th>ODF 1.1</th><th>ODF 1.2</th></tr>
			<xsl:for-each select="eavs">
			</xsl:for-each>
			</table>
			-->
			
			<!-- copyright and subversion id tag -->
			<hr/>
			<hr/>
			<xsl:text>2009 Copyright OASIS OIC TC</xsl:text>
			<br/>
			<xsl:text>SVN $Id$</xsl:text>
		</body>
	</html>
</xsl:template>

</xsl:stylesheet>
