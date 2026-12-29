"""Pluggable WhatsApp client interface for daily Panchangam notifications."""

from __future__ import annotations

from abc import ABC, abstractmethod
import os
from typing import Any

import requests


class WhatsAppClient(ABC):
    """Abstract base interface for WhatsApp message senders."""

    provider_name: str = "base"

    @abstractmethod
    def send_message(self, recipient: str, body: str) -> dict[str, Any]:
        """Send a text message to a single WhatsApp recipient."""

    def send_broadcast(self, recipients: list[str], body: str) -> list[dict[str, Any]]:
        """Send a text message to all configured recipients."""
        if not recipients:
            raise ValueError("At least one WhatsApp recipient is required.")
        results: list[dict[str, Any]] = []
        for recipient in recipients:
            results.append(self.send_message(recipient=recipient, body=body))
        return results


class _TwilioMessagesClient(WhatsAppClient):
    """Shared Twilio /Messages.json sender for WhatsApp and SMS channels."""

    def __init__(
        self,
        account_sid: str,
        auth_token: str,
        from_number: str,
        timeout: int = 15,
    ) -> None:
        self.account_sid = account_sid
        self.auth_token = auth_token
        self.from_number = self._normalize_address(from_number)
        self.timeout = timeout

    @abstractmethod
    def _normalize_address(self, number: str) -> str:
        """Normalize sender/recipient address for the Twilio channel."""

    def send_message(self, recipient: str, body: str) -> dict[str, Any]:
        url = f"https://api.twilio.com/2010-04-01/Accounts/{self.account_sid}/Messages.json"
        to_number = self._normalize_address(recipient)
        response = requests.post(
            url,
            auth=(self.account_sid, self.auth_token),
            data={
                "From": self.from_number,
                "To": to_number,
                "Body": body,
            },
            timeout=self.timeout,
        )
        response.raise_for_status()
        if not (200 <= response.status_code < 300):
            raise requests.HTTPError(
                f"Unexpected non-2xx Twilio status: {response.status_code}",
                response=response,
            )
        data = response.json()
        return {
            "provider": self.provider_name,
            "recipient": to_number,
            "message_id": data.get("sid"),
            "status": data.get("status"),
            "status_code": response.status_code,
        }


class TwilioSandboxClient(_TwilioMessagesClient):
    """Twilio WhatsApp Sandbox (and Twilio WhatsApp API) sender."""

    provider_name = "twilio"

    def __init__(
        self,
        account_sid: str,
        auth_token: str,
        from_number: str = "whatsapp:+14155238886",
        timeout: int = 15,
    ) -> None:
        super().__init__(
            account_sid=account_sid,
            auth_token=auth_token,
            from_number=from_number,
            timeout=timeout,
        )

    def _normalize_address(self, number: str) -> str:
        cleaned = number.strip()
        return cleaned if cleaned.startswith("whatsapp:") else f"whatsapp:{cleaned}"


class TwilioSMSClient(_TwilioMessagesClient):
    """Twilio SMS sender using E.164 From/To numbers without whatsapp: prefix."""

    provider_name = "twilio_sms"

    def _normalize_address(self, number: str) -> str:
        cleaned = number.strip().removeprefix("whatsapp:").strip()
        if not cleaned.startswith("+"):
            raise ValueError(f"SMS number must be in E.164 format (+...): {number!r}")
        return cleaned


class CallMeBotClient(WhatsAppClient):
    """CallMeBot WhatsApp gateway sender for personal/family testing."""

    provider_name = "callmebot"

    def __init__(self, default_api_key: str = "", timeout: int = 15) -> None:
        self.default_api_key = default_api_key.strip()
        self.timeout = timeout

    def _parse_recipient(self, recipient: str) -> tuple[str, str]:
        """Support 'phone:apikey' per-recipient format or default CALLMEBOT_API_KEY."""
        cleaned = recipient.strip()
        if ":" in cleaned:
            phone, api_key = cleaned.split(":", 1)
            return phone.strip(), api_key.strip()
        if not self.default_api_key:
            raise ValueError(
                "CALLMEBOT_API_KEY is required when recipient does not include ':apikey'."
            )
        return cleaned, self.default_api_key

    def send_message(self, recipient: str, body: str) -> dict[str, Any]:
        phone, api_key = self._parse_recipient(recipient)
        response = requests.get(
            "https://api.callmebot.com/whatsapp.php",
            params={
                "phone": phone,
                "text": body,
                "apikey": api_key,
            },
            timeout=self.timeout,
        )
        response.raise_for_status()
        return {
            "provider": self.provider_name,
            "recipient": phone,
            "status": "sent",
            "status_code": response.status_code,
            "response_text": response.text.strip(),
        }


class MetaCloudAPIClient(WhatsAppClient):
    """Meta WhatsApp Cloud API sender (drop-in upgrade for production)."""

    provider_name = "meta"

    def __init__(
        self,
        access_token: str,
        phone_number_id: str,
        api_version: str = "v21.0",
        timeout: int = 15,
    ) -> None:
        self.access_token = access_token
        self.phone_number_id = phone_number_id
        self.api_version = api_version
        self.timeout = timeout

    def send_message(self, recipient: str, body: str) -> dict[str, Any]:
        url = (
            f"https://graph.facebook.com/{self.api_version}/"
            f"{self.phone_number_id}/messages"
        )
        to_number = recipient.strip().removeprefix("whatsapp:").lstrip("+")
        response = requests.post(
            url,
            headers={
                "Authorization": f"Bearer {self.access_token}",
                "Content-Type": "application/json",
            },
            json={
                "messaging_product": "whatsapp",
                "recipient_type": "individual",
                "to": to_number,
                "type": "text",
                "text": {"preview_url": False, "body": body},
            },
            timeout=self.timeout,
        )
        response.raise_for_status()
        data = response.json()
        messages = data.get("messages", [{}])
        return {
            "provider": self.provider_name,
            "recipient": to_number,
            "message_id": messages[0].get("id") if messages else None,
            "status": "sent",
            "status_code": response.status_code,
        }


def parse_recipients(
    raw: str | None = None,
    env_var: str = "WHATSAPP_RECIPIENTS",
) -> list[str]:
    """Parse comma-separated recipient numbers from environment."""
    value = raw if raw is not None else os.getenv(env_var, "")
    return [item.strip() for item in value.split(",") if item.strip()]


def get_sms_client() -> TwilioSMSClient | None:
    """Instantiate Twilio SMS fallback client from environment variables."""
    sid = os.getenv("TWILIO_ACCOUNT_SID", "").strip()
    token = os.getenv("TWILIO_AUTH_TOKEN", "").strip()
    from_num = os.getenv("TWILIO_SMS_FROM", "").strip()
    if not sid or not token or not from_num:
        return None
    return TwilioSMSClient(account_sid=sid, auth_token=token, from_number=from_num)


def get_notification_client() -> tuple[WhatsAppClient | None, list[str], str]:
    """Return (client, recipients, channel) based on NOTIFICATION_CHANNEL."""
    channel = os.getenv("NOTIFICATION_CHANNEL", "whatsapp").strip().lower() or "whatsapp"
    if channel == "sms":
        return get_sms_client(), parse_recipients(env_var="SMS_RECIPIENTS"), "sms"
    if channel == "whatsapp":
        return get_whatsapp_client(), parse_recipients(env_var="WHATSAPP_RECIPIENTS"), "whatsapp"
    raise ValueError(f"Unsupported NOTIFICATION_CHANNEL: {channel!r}")


def get_whatsapp_client() -> WhatsAppClient | None:
    """Instantiate configured WhatsApp provider from environment variables.

    Returns None when no provider credentials are configured so sync jobs can
    still update JSON data cleanly without failing on missing secrets.
    """
    provider = os.getenv("WHATSAPP_PROVIDER", "").strip().lower()

    if not provider:
        if os.getenv("TWILIO_ACCOUNT_SID") and os.getenv("TWILIO_AUTH_TOKEN"):
            provider = "twilio"
        elif os.getenv("WHATSAPP_CLOUD_ACCESS_TOKEN") and os.getenv("WHATSAPP_PHONE_NUMBER_ID"):
            provider = "meta"
        elif os.getenv("CALLMEBOT_API_KEY"):
            provider = "callmebot"
        else:
            return None

    if provider == "twilio":
        sid = os.getenv("TWILIO_ACCOUNT_SID", "").strip()
        token = os.getenv("TWILIO_AUTH_TOKEN", "").strip()
        if not sid or not token:
            return None
        from_num = os.getenv("TWILIO_WHATSAPP_FROM", "whatsapp:+14155238886").strip()
        return TwilioSandboxClient(account_sid=sid, auth_token=token, from_number=from_num)

    if provider == "callmebot":
        api_key = os.getenv("CALLMEBOT_API_KEY", "").strip()
        if not api_key and ":" not in os.getenv("WHATSAPP_RECIPIENTS", ""):
            return None
        return CallMeBotClient(default_api_key=api_key)

    if provider == "meta":
        token = os.getenv("WHATSAPP_CLOUD_ACCESS_TOKEN", "").strip()
        phone_id = os.getenv("WHATSAPP_PHONE_NUMBER_ID", "").strip()
        if not token or not phone_id:
            return None
        return MetaCloudAPIClient(access_token=token, phone_number_id=phone_id)

    raise ValueError(f"Unsupported WHATSAPP_PROVIDER: {provider!r}")
