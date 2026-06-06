//
//  CoppelColors.swift
//  atenea
//
//  SEDECO Brand Colors - Secretaría de Desarrollo Económico, CDMX
//

import SwiftUI

extension Color {
    // MARK: - SEDECO Primary Palette

    /// SEDECO Red - Primary brand color
    /// HEX: #C8102E
    static let sedecoRed = Color(hex: "C8102E")

    /// SEDECO Gold - Accent brand color
    /// HEX: #C4A435
    static let sedecoGold = Color(hex: "C4A435")

    /// SEDECO Ink - Dark primary
    /// HEX: #1A1A2E
    static let sedecoInk = Color(hex: "1A1A2E")

    /// SEDECO Red Dark
    /// HEX: #A00D24
    static let sedecoRedDark = Color(hex: "A00D24")

    /// SEDECO Red Light
    /// HEX: #F8D6DC
    static let sedecoRedLight = Color(hex: "F8D6DC")

    /// SEDECO Background
    /// HEX: #F8F9FA
    static let sedecoBackground = Color(hex: "F8F9FA")

    // MARK: - Coppel aliases → SEDECO (backward compatibility)

    /// Coppel Blue → SEDECO Red
    static let coppelBlue = sedecoRed

    /// Coppel Yellow → SEDECO Gold
    static let coppelYellow = sedecoGold

    /// Coppel Dark Blue → SEDECO Ink
    static let coppelDarkBlue = sedecoInk

    /// Coppel Medium Blue → SEDECO Red Dark
    static let coppelMediumBlue = sedecoRedDark

    /// Coppel Light Blue → SEDECO Red Light
    static let coppelLightBlue = sedecoRedLight

    // MARK: - Secondary Palette - Greens

    /// Lime
    static let coppelLime = Color(hex: "88FF4D")

    /// Green
    static let coppelGreen = Color(hex: "0ABF4F")

    /// Dark Green
    static let coppelDarkGreen = Color(hex: "005E3E")

    // MARK: - Secondary Palette - Purples

    /// Pink
    static let coppelPink = Color(hex: "FDA1FB")

    /// Purple
    static let coppelPurple = Color(hex: "7D42FF")

    /// Dark Purple
    static let coppelDarkPurple = Color(hex: "4C04B2")

    // MARK: - Secondary Palette - Reds

    /// Red
    static let coppelRed = Color(hex: "FF594D")

    /// Crimson
    static let coppelCrimson = Color(hex: "7A2627")

    /// Orange
    static let coppelOrange = Color(hex: "FFAE43")

    // MARK: - Secondary Palette - Neutrals

    /// Brown
    static let coppelBrown = Color(hex: "66451D")

    /// Tan
    static let coppelTan = Color(hex: "B99B7B")

    /// Beige
    static let coppelBeige = Color(hex: "EEE8E3")

    /// Light Grey
    static let coppelLightGrey = Color(hex: "C9C9C9")

    /// Grey
    static let coppelGrey = Color(hex: "8C8C8C")

    /// Dark Grey
    static let coppelDarkGrey = Color(hex: "4A4A4A")

    // MARK: - Semantic Colors

    /// Primary background color
    static let primaryBackground = sedecoRed

    /// Secondary background color
    static let secondaryBackground = Color.white

    /// Primary text color on light backgrounds
    static let primaryText = sedecoInk

    /// Primary text color on dark backgrounds
    static let primaryTextInverted = Color.white

    /// Accent color for CTAs and highlights
    static let accent = sedecoGold

    /// Success state color
    static let success = coppelGreen

    /// Warning state color
    static let warning = coppelOrange

    /// Error state color
    static let error = coppelRed

    /// Info state color
    static let info = sedecoRedLight
}

// MARK: - Category Colors

extension Color {
    /// Category color assignments
    enum CoppelCategory {
        static let muebles = Color.coppelBrown
        static let zapateria = Color.coppelTan
        static let deportes = Color.coppelDarkGreen
        static let celulares = Color.coppelGreen
        static let juguetes = Color.coppelOrange
        static let mascotas = Color.coppelCrimson
        static let ropa = Color.coppelDarkPurple
        static let motos = Color.coppelGrey
        static let banCoppel = Color.sedecoRedDark
        static let cajas = Color.sedecoGold
        static let libros = Color.coppelBeige
        static let lineaBlanca = Color.coppelLightGrey
        static let cocina = Color.coppelDarkGrey
        static let electronica = Color.coppelLime
        static let bebesNinos = Color.coppelPink
        static let accesorios = Color.coppelRed
        static let belleza = Color.coppelPurple
        static let ferreteria = Color.coppelGrey
        static let servicios = Color.sedecoRedLight
        static let servicioCliente = Color.sedecoGold
    }
}

// MARK: - Gradients

extension LinearGradient {
    /// SEDECO primary gradient
    static let coppelBlueGradient = LinearGradient(
        colors: [Color.sedecoInk, Color.sedecoRedDark, Color.sedecoRed, Color.sedecoRedLight],
        startPoint: .leading,
        endPoint: .trailing
    )

    /// Full spectrum gradient
    static let coppelFullSpectrum = LinearGradient(
        colors: [
            Color.sedecoRed,
            Color.sedecoRedLight,
            Color.coppelGreen,
            Color.coppelLime,
            Color.sedecoGold
        ],
        startPoint: .leading,
        endPoint: .trailing
    )

    /// Warm gradient (Lime to Red)
    static let coppelWarmGradient = LinearGradient(
        colors: [
            Color.coppelLime,
            Color.sedecoGold,
            Color.coppelOrange,
            Color.coppelRed
        ],
        startPoint: .leading,
        endPoint: .trailing
    )

    /// Vibrant gradient (Orange to Purple)
    static let coppelVibrantGradient = LinearGradient(
        colors: [
            Color.coppelOrange,
            Color.coppelRed,
            Color.coppelPink,
            Color.coppelPurple,
            Color.coppelDarkPurple
        ],
        startPoint: .leading,
        endPoint: .trailing
    )
}
