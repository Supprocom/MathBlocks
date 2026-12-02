namespace Supprocom.MathBlocks.Tests.PrecisionProof;

/// <summary>The route a cost-matrix row was timed on. The names are what the route column of the TSV holds.</summary>
internal enum CostRoute
{
    /// <summary>CoreCLR (hardware float or double); route name coreclr.</summary>
    CoreClr,

    /// <summary>The device, with the device's own arithmetic (Double: native fp64); route name device.</summary>
    Device,

    /// <summary>The device, Double computed from 32-bit integer operations (MathBlockDoubleRoute.Emulated); route name device-soft.</summary>
    DeviceSoft
}
