import json
import os
import logging
import subprocess
from web3 import Web3
from solcx import compile_source, install_solc

# -----------------------------
# Configuration
# -----------------------------

GANACHE_URL = "http://127.0.0.1:7545"
SOLC_VERSION = "0.8.0"

SOL_PATH = r"C:\Users\ishit\Downloads\forensicevidence\forensicevidence\blockchain\contract\evidence.sol"
DEPLOY_PATH = r"C:\Users\ishit\Downloads\forensicevidence\forensicevidence\blockchain\contract\evidence_deployed.json"
IPFS_PATH = r"C:\ipfs\ipfs.exe"

# -----------------------------
# Logging
# -----------------------------

logging.basicConfig(level=logging.INFO)
logger = logging.getLogger(__name__)

# -----------------------------
# Connect to Ganache
# -----------------------------

install_solc(SOLC_VERSION)

w3 = Web3(Web3.HTTPProvider(GANACHE_URL))

if not w3.is_connected():
    raise Exception("❌ Ganache not connected")

w3.eth.default_account = w3.eth.accounts[0]

# -----------------------------
# Compile Contract
# -----------------------------

with open(SOL_PATH, "r") as f:
    source_code = f.read()

compiled_sol = compile_source(source_code, solc_version=SOLC_VERSION)
contract_interface = compiled_sol["<stdin>:EvidenceContract"]

# -----------------------------
# Deploy or Load Contract
# -----------------------------

if os.path.exists(DEPLOY_PATH):

    with open(DEPLOY_PATH, "r") as f:
        deploy_data = json.load(f)

    contract = w3.eth.contract(
        address=deploy_data["address"],
        abi=deploy_data["abi"]
    )

    logger.info("✔ Contract loaded")

else:

    EvidenceContract = w3.eth.contract(
        abi=contract_interface["abi"],
        bytecode=contract_interface["bin"]
    )

    tx_hash = EvidenceContract.constructor().transact()
    receipt = w3.eth.wait_for_transaction_receipt(tx_hash)

    contract = w3.eth.contract(
        address=receipt.contractAddress,
        abi=contract_interface["abi"]
    )

    with open(DEPLOY_PATH, "w") as f:
        json.dump({
            "address": receipt.contractAddress,
            "abi": contract_interface["abi"]
        }, f)

    logger.info(f"✔ Contract deployed at {receipt.contractAddress}")

# -----------------------------
# IPFS Upload Function
# -----------------------------

def upload_to_ipfs(file_path):

    if not os.path.exists(file_path):
        raise Exception("File does not exist")

    result = subprocess.run(
        [IPFS_PATH, "add", file_path],
        capture_output=True,
        text=True
    )

    if result.returncode != 0:
        raise Exception(result.stderr)

    # Output: added <CID> filename
    output = result.stdout.strip().split()
    ipfs_hash = output[1]

    logger.info(f"✔ Uploaded to IPFS: {ipfs_hash}")

    return ipfs_hash

# -----------------------------
# Safe Contract Helpers
# -----------------------------

def safe_contract_call(func, *args):
    try:
        return getattr(contract.functions, func)(*args).call()
    except Exception as e:
        logger.error(e)
        raise


def safe_contract_transact(func, *args):
    try:
        tx = getattr(contract.functions, func)(*args).transact()
        return w3.eth.wait_for_transaction_receipt(tx)
    except Exception as e:
        logger.error(e)
        raise

# -----------------------------
# Add Evidence With File
# -----------------------------

def add_evidence(
    crimeId,
    staffId,
    staffName,
    description,
    collectedDate,
    verified,
    file_path
):

    ipfs_hash = upload_to_ipfs(file_path)

    receipt = safe_contract_transact(
        "addEvidence",
        crimeId,
        staffId,
        staffName,
        description,
        collectedDate,
        verified,
        ipfs_hash
    )

    logger.info("✔ Evidence stored in blockchain")
    return receipt


# -----------------------------
# Example Usage
# -----------------------------

if __name__ == "__main__":

    receipt = add_evidence(
        101,
        5001,
        "Officer John",
        "Fingerprint evidence",
        "2026-02-12",
        "Pending",
        r"C:\path\to\report.pdf"  # CHANGE THIS
    )

    print("Transaction:", receipt.transactionHash.hex())
