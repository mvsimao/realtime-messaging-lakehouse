"""PySpark unit and integration tests for Silver sanitization and Gold analytical marts."""

from __future__ import annotations

import json
from datetime import datetime

import pytest
from pyspark.sql import SparkSession

from lakehouse.gold.aggregate_gold_marts import (
    compute_bot_performance_mart,
    compute_delivery_funnel_mart,
    compute_llm_cost_and_latency_mart,
)
from lakehouse.silver.transform_silver import transform_bronze_df


@pytest.fixture(scope="module")
def spark() -> SparkSession:
    session = (
        SparkSession.builder.appName("Lakehouse-Unit-Tests")
        .master("local[2]")
        .config("spark.sql.shuffle.partitions", "2")
        .config("spark.ui.enabled", "false")
        .getOrCreate()
    )
    yield session
    session.stop()


def _build_bronze_rows() -> list[tuple[str, datetime]]:
    ingested = datetime(2026, 1, 15, 12, 0, 0)
    ev1 = {
        "event_id": "evt-001",
        "conversation_id": "conv-1",
        "channel": "whatsapp",
        "direction": "outbound",
        "status": "read",
        "message_type": "text",
        "content_length": 120,
        "timestamp": "2026-01-15T11:55:00",
        "user_id_hash": "a" * 64,
        "bot_id": "bot-support-v2",
        "is_handoff_to_human": False,
        "error_code": None,
        "llm_telemetry": {
            "model_name": "gemini-2.5-flash",
            "prompt_tokens": 1000,
            "completion_tokens": 500,
            "latency_ms": 400.0,
            "intent_detected": "order_status",
            "confidence_score": 0.96,
        },
    }
    ev2 = {
        "event_id": "evt-002",
        "conversation_id": "conv-1",
        "channel": "whatsapp",
        "direction": "outbound",
        "status": "delivered",
        "message_type": "text",
        "content_length": 80,
        "timestamp": "2026-01-15T11:56:00",
        "user_id_hash": "a" * 64,
        "bot_id": "bot-support-v2",
        "is_handoff_to_human": True,
        "error_code": None,
        "llm_telemetry": {
            "model_name": "gemini-2.5-flash",
            "prompt_tokens": 2000,
            "completion_tokens": 1000,
            "latency_ms": 600.0,
            "intent_detected": "human_escalation",
            "confidence_score": 0.88,
        },
    }
    ev3_failed = {
        "event_id": "evt-003",
        "conversation_id": "conv-2",
        "channel": "instagram",
        "direction": "outbound",
        "status": "failed",
        "message_type": "text",
        "content_length": 40,
        "timestamp": "2026-01-15T11:57:00",
        "user_id_hash": "b" * 64,
        "bot_id": "bot-sales-v1",
        "is_handoff_to_human": False,
        "error_code": "RATE_LIMIT",
        "llm_telemetry": None,
    }
    # Includes an intentional duplicate of ev1 and a malformed JSON payload
    return [
        (json.dumps(ev1), ingested),
        (json.dumps(ev1), ingested),
        (json.dumps(ev2), ingested),
        (json.dumps(ev3_failed), ingested),
        ("{corrupted_json", ingested),
    ]


def test_silver_transform_parses_deduplicates_and_drops_malformed(spark: SparkSession) -> None:
    bronze_df = spark.createDataFrame(_build_bronze_rows(), ["raw_payload", "ingested_at"])
    silver_df = transform_bronze_df(bronze_df, is_streaming=False)

    assert silver_df.count() == 3
    rows = {r["event_id"]: r for r in silver_df.collect()}
    assert rows["evt-001"]["llm_model"] == "gemini-2.5-flash"
    assert rows["evt-001"]["llm_prompt_tokens"] == 1000
    assert rows["evt-003"]["llm_model"] is None


def test_gold_bot_performance_mart(spark: SparkSession) -> None:
    bronze_df = spark.createDataFrame(_build_bronze_rows(), ["raw_payload", "ingested_at"])
    silver_df = transform_bronze_df(bronze_df, is_streaming=False)

    mart = compute_bot_performance_mart(silver_df)
    rows = {r["bot_id"]: r for r in mart.collect()}

    wa = rows["bot-support-v2"]
    assert wa["total_messages"] == 2
    assert wa["distinct_conversations"] == 1
    assert wa["unique_users_reached"] == 1
    assert wa["human_handoff_rate_pct"] == 50.0
    assert wa["avg_message_chars"] == 100.0


def test_gold_llm_cost_and_latency_mart(spark: SparkSession) -> None:
    bronze_df = spark.createDataFrame(_build_bronze_rows(), ["raw_payload", "ingested_at"])
    silver_df = transform_bronze_df(bronze_df, is_streaming=False)

    mart = compute_llm_cost_and_latency_mart(silver_df)
    rows = mart.collect()

    assert len(rows) == 1
    r = rows[0]
    assert r["total_llm_invocations"] == 2
    assert r["total_prompt_tokens"] == 3000
    assert r["total_completion_tokens"] == 1500
    assert r["avg_latency_ms"] == 500.0
    # 3000 * 0.00000015 + 1500 * 0.00000060 = 0.00045 + 0.0009 = 0.00135 -> rounded 4 decimals = 0.0014
    assert r["estimated_llm_cost_usd"] == pytest.approx(0.0014, abs=1e-4)


def test_gold_delivery_funnel_mart_handles_zero_delivered_safely(spark: SparkSession) -> None:
    bronze_df = spark.createDataFrame(_build_bronze_rows(), ["raw_payload", "ingested_at"])
    silver_df = transform_bronze_df(bronze_df, is_streaming=False)

    mart = compute_delivery_funnel_mart(silver_df)
    rows = {r["channel"]: r for r in mart.collect()}

    wa = rows["whatsapp"]
    assert wa["total_outbound_sent"] == 2
    assert wa["total_delivered"] == 2
    assert wa["total_read"] == 1
    assert wa["delivery_rate_pct"] == 100.0
    assert wa["read_rate_pct"] == 50.0

    ig = rows["instagram"]
    assert ig["total_outbound_sent"] == 1
    assert ig["total_delivered"] == 0
    assert ig["total_failed"] == 1
    assert ig["delivery_rate_pct"] == 0.0
    assert ig["read_rate_pct"] == 0.0
