/** 
 * Quick and very dirty ODF encryption
 *
 * You'll need to have the separate .xml parts in place (not zipped) 
 * and create/update the manifest.xml and zip the package manually
 *
 * Using BouncyCastle because Java PBEKeySpec only accepts char[],
 * and we need byte[] for inserting the hashed password
 * 
 * Usage: odfencrypt.groovy
 *
 * Required: Groovy, Java 1.6, Bouncycastle, Apache Commons Codec
 *
 * $Id$
 * $Copyright$
 */

import java.security.SecureRandom;
import java.io.File;
import java.util.Date;
import java.util.zip.Deflater;

import org.apache.commons.codec.binary.Base64;
import org.apache.commons.codec.binary.Hex;

import org.bouncycastle.crypto.BufferedBlockCipher;
import org.bouncycastle.crypto.digests.SHA1Digest;
import org.bouncycastle.crypto.engines.BlowfishEngine;
import org.bouncycastle.crypto.generators.PKCS5S2ParametersGenerator;
import org.bouncycastle.crypto.modes.CFBBlockCipher;
import org.bouncycastle.crypto.params.ParametersWithIV;

// output file for all the encryption parameters
def fparam = new File("encryption.txt");
fparam.delete();


// hash password to create start key
def password = "secret".bytes;
def hash = new byte[20];
def sha = new SHA1Digest();
sha.update(password, 0, password.length);
sha.doFinal(hash, 0);

// files to encrypt, they need to be in this directory
def files = [ "content.xml", "meta.xml", "settings.xml", "styles.xml" ];

files.each { f ->
	def raw = new File(f).readBytes();

	// compress file before encrypting it
	// using DEFLATE, "nowrap" = no crc / headers
	// (assume compressed file will be smaller)
	def deflated = new byte[raw.length];
	def deflater = new Deflater(Deflater.DEFLATED, true);
	deflater.setInput(raw);
	deflater.finish();
	def dlen = deflater.deflate(deflated);

	// SHA1/1K checksum of compressed (unencrypted) file
	def hash1k = new byte[20];
	def sha1k = new SHA1Digest();
	sha1k.update(deflated, 0, dlen > 1024 ? 1024 : dlen);
	sha1k.doFinal(hash1k, 0);

	// generate random 16 byte salt and 8 byte IV
	def rnd = new SecureRandom();
	rnd.setSeed(new Date().time);
	def iv = new byte[8];
	rnd.nextBytes(iv);
	def salt = new byte[16];
	rnd.nextBytes(salt);
	
	// derive 128-bit key from hashed password, salt, 1024 iterations
	def iter = 1024
	def generator = new PKCS5S2ParametersGenerator();
	generator.init(hash, salt, iter);
	def derived = generator.generateDerivedParameters(128);

	// actually, one could also derive IV with generateDerived...
	// but let's follow the steps in the ODF spec and use the IV
	// generated with the RNG
	def params = new ParametersWithIV(derived, iv); 

	// encrypt with Blowfish in CFB, 64 bit block size
	def blowfish = new CFBBlockCipher(new BlowfishEngine(), 64);
	def cipher = new BufferedBlockCipher(blowfish);
	def encrypted = new byte[dlen];
	blowfish.init(true, params);
	def clen = cipher.processBytes(deflated, 0, dlen, encrypted, 0);
	cipher.doFinal(encrypted, clen); // superfluous ?

	// write encrypted result
	new File("odtenc").mkdir();
	def res = new File("odtenc" + File.separator + f);
	res.delete();
	res.append(encrypted);

	// write out parameters, you'll need these in the manifest
	fparam.append("FILE : " + f + "\n");
	fparam.append("sha1/1K b64: " + Base64.encodeBase64String(hash1k));
	fparam.append("Salt b64: " + Base64.encodeBase64String(salt));
	fparam.append("IV b64: " + Base64.encodeBase64String(iv));
	fparam.append("\n");
}

