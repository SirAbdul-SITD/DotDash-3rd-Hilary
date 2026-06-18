// lib/utils/constants.dart
import 'package:flutter/material.dart';

// ── DotDash palette: clean slate + ink fill + coral accent ──────────────
const Color kBg          = Color(0xFF12141C);
const Color kSurface     = Color(0xFF1C1F2B);
const Color kBorder      = Color(0xFF333848);
const Color kAccent      = Color(0xFFFF6B6B); // coral
const Color kCellEmpty   = Color(0xFF222633);
const Color kCellFill    = Color(0xFFF2F4FA); // ink
const Color kCellX       = Color(0xFF4A5066);
const Color kClueText    = Color(0xFFB8C0D8);
const Color kClueDone    = Color(0xFF5A6480);
const Color kThickLine   = Color(0xFF4A5066);
const Color kTextPrimary = Color(0xFFEDF0F7);
const Color kTextDim     = Color(0xFF8A92A8);

const Color kStarOn  = Color(0xFFFFD54F);
const Color kStarOff = Color(0xFF2A2F3D);

const Color kEasyColor   = Color(0xFF4ECDC4);
const Color kMediumColor = Color(0xFFFFD166);
const Color kHardColor   = Color(0xFFFF6B6B);

const int kTotalLevels = 150;

TextStyle techno(double size,
        {Color color = kTextPrimary,
        FontWeight weight = FontWeight.bold,
        double letterSpacing = 1.5}) =>
    TextStyle(
        fontSize: size, color: color, fontWeight: weight,
        letterSpacing: letterSpacing);
