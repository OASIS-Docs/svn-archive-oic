/** 
 * Quick and very dirty ODF signing
 *
 * You'll need to add the documentsignatures to the zip / ODF package manually
 *
 * Usage: odfsign.groovy file_to_sign sig_keystore_alias
 *
 * Required: Groovy, Java 1.6
 *
 * $Id$
 * $Copyright$
 */

import java.security.*;
import java.security.cert.*;

import java.text.*;

import java.util.*; 
import java.util.zip.*;

import javax.security.auth.x500.*;

import javax.xml.crypto.*;
import javax.xml.crypto.dsig.*;
import javax.xml.crypto.dsig.dom.*;
import javax.xml.crypto.dsig.keyinfo.*; 
import javax.xml.crypto.dsig.spec.*;
import javax.xml.crypto.dom.*;
 
import javax.xml.parsers.*;
import javax.xml.transform.*;
import javax.xml.transform.dom.*;
import javax.xml.transform.stream.*;

import org.w3c.dom.*;


/* unsigned ODF file */
File infile = new File(args[0]);


/* Dereference "URIs" (file names) in ZIP */
class ZipURIDereferencer implements URIDereferencer {
	private ZipFile z;
	
	ZipURIDereferencer(ZipFile z) {
		this.z = z
	}
	
	/* get the file stream */
	Data dereference (URIReference uri, XMLCryptoContext ctx) {
		// URI is the file inside the zip
		String f = uri.getURI().toString();
		ZipEntry e = z.getEntry(f);
		return new OctetStreamData(z.getInputStream(e));
	}
}


/* XML canonicalization */
def CanonicalizationMethod assembleC14N(XMLSignatureFactory fac) {
	ExcC14NParameterSpec cspec = null
	return fac.newCanonicalizationMethod(
		CanonicalizationMethod.INCLUSIVE, (ExcC14NParameterSpec) cspec);
}


/* generate a list of transformations */
def List assembleTransform(XMLSignatureFactory fac) {
	ArrayList translist = new ArrayList();

	Transform transf = 
		fac.newTransform(CanonicalizationMethod.INCLUSIVE, 
		(TransformParameterSpec) null);
	translist.add(transf);

	return translist;
}


/* various implementation-specific objects */
/* For example, OOo uses a signature date object */
/* just an example */
def ArrayList assembleObjects(XMLSignatureFactory fac) {
	ArrayList objlist = new ArrayList();
	
	DocumentBuilderFactory docfac = DocumentBuilderFactory.newInstance();
	DocumentBuilder builder = docfac.newDocumentBuilder();
	Document doc = builder.newDocument();
	
	/* current date */
	Date now = new Date();
	SimpleDateFormat sdf = new SimpleDateFormat("yyyy-MM-dd'T'HH:mm:ss");
	String dcdate = sdf.format(now);
	
	Element el = 
		doc.createElementNS("http://purl.org/dc/elements/1.1/", "dc:date");
	el.setTextContent(dcdate);
	
	DOMStructure ds = new DOMStructure(el);
	
	SignatureProperty prop = fac.newSignatureProperty(
		Collections.singletonList(ds), "#ID_signature", "ID_sign_date");
	SignatureProperties props = fac.newSignatureProperties(
		Collections.singletonList(prop), null);
	XMLObject xobj = fac.newXMLObject(
		Collections.singletonList(props), null, null, null);
	
	objlist.add(xobj);
	
	return objlist;
}


/* reference list, these are the files inside the ODF */
def ArrayList assembleReferences(XMLSignatureFactory fac, File infile, List translist) {
	DigestMethod digm = fac.newDigestMethod(DigestMethod.SHA1, null);
	ArrayList reflist = new ArrayList();
	
	/* get all files inside the ODF zip package */
	ZipFile zip = new ZipFile(infile, ZipFile.OPEN_READ);
	zip.entries().each { entry ->
		String name = entry.getName();
	
		/* ignore directories */
		if (! name.endsWith("/")) {
			Reference ref = null;

            /* transforming zero-byte xml files will generate Exception */
			if (name.toLowerCase().endsWith(".xml") && (entry.getSize() > 0)) {
				ref = fac.newReference(name, digm, translist, null, null);
			} else {
				ref = fac.newReference(name, digm);
			}
			reflist.add(ref);
		}
	}
	return reflist;
}


/* assemble the XML-DSIG KeyInfo structure */
def KeyInfo assembleKeyInfo(XMLSignatureFactory fac, KeyStore ks, String alias) {
	ArrayList x509list = new ArrayList();

	KeyInfoFactory keyfact = fac.getKeyInfoFactory();

	/* mimic OOo by adding the (optional) IssuerSerial, using RFC1779 */
	
	X509Certificate cert = ks.getCertificate(alias);
	String name = 
		cert.getIssuerX500Principal().getName(X500Principal.RFC1779);
	BigInteger serial = cert.getSerialNumber();
	X509IssuerSerial issuer = keyfact.newX509IssuerSerial(name, serial);
	x509list.add(issuer);

	/* add the certificate chain */
	X509Certificate[] cc = ks.getCertificateChain(alias);
	x509list.addAll(Arrays.asList(cc));		
	
	X509Data x509data = keyfact.newX509Data(x509list);
	
	return keyfact.newKeyInfo(Collections.singletonList(x509data));
}


/* signature method */
def SignedInfo assembleSignInfo(XMLSignatureFactory fac,
			CanonicalizationMethod canm, List reflist) {	
	SignatureMethod sigm =
		fac.newSignatureMethod(SignatureMethod.RSA_SHA1, null);
	return fac.newSignedInfo(canm, sigm, reflist);
}


/* DOM Sign Context */
def DOMSignContext assembleContext(KeyStore ks, String alias, File infile) {
	ZipFile zip = new ZipFile(infile);
	
	node = createDom();

	PrivateKey privkey = ks.getKey(alias, "secret".toCharArray());
	DOMSignContext domctx = new DOMSignContext(privkey, node);
	ZipURIDereferencer zderef = new ZipURIDereferencer(zip);
	domctx.setURIDereferencer(zderef);

	// namespace prefix like xmldsig-core
	domctx.putNamespacePrefix("http://www.w3.org/2000/09/xmldsig#", "ds");
	
	return domctx;
}


/* create an empty document-signatures XML file */
def Node createDom() {
	DocumentBuilderFactory docfac = 
		DocumentBuilderFactory.newInstance();
	DocumentBuilder builder = docfac.newDocumentBuilder();
	Document doc = builder.newDocument();
	
	String nsoasis = 
		"urn:oasis:names:tc:opendocument:xmlns:digitalsignature:1.0";
	String nsdsig = "http://www.w3.org/2000/09/xmldsig#";
	String xmlns = "http://www.w3.org/2000/xmlns/";

	Element el = doc.createElementNS(nsoasis, "dsig:document-signatures");
	el.setAttributeNS(xmlns, "xmlns:dsig", nsoasis);
	el.setAttributeNS(xmlns, "xmlns:ds", nsdsig); 

	return el;
}


/* write result to a file */
def writeResult(Node node) {
	File fdocsig = new File("documentsignatures.xml");
	TransformerFactory tf = TransformerFactory.newInstance();
	Transformer t = tf.newTransformer();
	t.transform(new DOMSource(node), new StreamResult(fdocsig));
}


/* create keystore */
def createKeyStore() {
	KeyStore ks = KeyStore.getInstance("PKCS12");
	FileInputStream dummy = new FileInputStream("dummycert.p12");
	ks.load(dummy, "secret".toCharArray());

   	return ks;
}


/** "MAIN" */

/* create keystore */
KeyStore ks = createKeyStore();
String alias = "Dummy Signature";

/* prepare for XML signature */
XMLSignatureFactory fac = XMLSignatureFactory.getInstance("DOM");

CanonicalizationMethod canm = assembleC14N(fac);
List translist = assembleTransform(fac);
List reflist = assembleReferences(fac, infile, translist);
// List objlist = assembleObjects(fac);
List objlist = null;
KeyInfo keyinfo = assembleKeyInfo(fac, ks, alias);
SignedInfo siginfo = assembleSignInfo(fac, canm, reflist);
DOMSignContext domctx = assembleContext(ks, alias, infile);

XMLSignature signature = fac.newXMLSignature(siginfo, keyinfo, objlist,
	"ID_sig", null);
signature.sign(domctx);

writeResult(domctx.getParent());

