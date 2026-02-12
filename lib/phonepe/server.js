const express = require("express");
const crypto = require("crypto");
const axios = require("axios");
const app = express();

app.use(express.json());

const MERCHANT_ID = "PGTESTPAYUAT";
const SALT_KEY = "099eb0cd-02cf-4e2a-8aca-3e6c6aff0399";
const SALT_INDEX = "1";
const BASE_URL = "https://api-preprod.phonepe.com";

app.post("/token", async (req, res) => {
  try {
    const payload = {
      grantType: "client_credentials",
      merchantId: MERCHANT_ID
    };
    const base64 = Buffer.from(JSON.stringify(payload)).toString("base64");

    const apiPath = "/apis/pg-sandbox/v1/oauth/token";
    const hash = crypto
      .createHash("sha256")
      .update(base64 + apiPath + SALT_KEY)
      .digest("hex");

    const xverify = `${hash}###${SALT_INDEX}`;

    const response = await axios.post(
      BASE_URL + apiPath,
      { request: base64 },
      {
        headers: {
          "Content-Type": "application/json",
          "X-VERIFY": xverify,
          "X-CLIENT-ID": MERCHANT_ID
        }
      }
    );

    res.send(response.data);
  } catch (e) {
    res.status(500).send({ error: e.message });
  }
});

app.listen(3000, () => console.log("Running on port 3000"));
