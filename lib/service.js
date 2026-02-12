import crypto from "crypto";
import axios from "axios";

const merchantId = "PGTESTPAYUAT";
const saltKey = "099eb0cd-02cf-4e2a-8aca-3e6c6aff0399";
const saltIndex = "1";

const generateToken = async () => {
  const body = {
    merchantId: merchantId,
    merchantTransactionId: "ORDER" + Date.now(),
    merchantUserId: "USER" + Date.now(),
    amount: 10000, // amount in paise (e.g. ₹100.00 = 10000)
    redirectUrl: "https://webhook.site/9f6f029c-f58a-4cca-b91b-be5d5a3cacf2",
    redirectMode: "REDIRECT",
    callbackUrl: "https://webhook.site/9f6f029c-f58a-4cca-b91b-be5d5a3cacf2",
    paymentInstrument: {
      type: "PAY_PAGE",
    },
  };

  const base64Body = Buffer.from(JSON.stringify(body)).toString("base64");
  const apiEndpoint = "/pg/v1/pay";
  const checksum = crypto
    .createHash("sha256")
    .update(base64Body + apiEndpoint + saltKey)
    .digest("hex") + "###" + saltIndex;

  const headers = {
    "Content-Type": "application/json",
    "X-VERIFY": checksum,
    "accept": "application/json",
  };

  const response = await axios.post(
    "https://api-preprod.phonepe.com/apis/pg-sandbox/pg/v1/pay",
    { request: base64Body },
    { headers }
  );

  console.log("TOKEN RESPONSE:", response.data);
};

generateToken();
