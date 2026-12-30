return {
 Enabled=true, EnableVisualSwap=false, UseReflectedOutputFallback=true,
 RegistryRefreshIntervalMs=0, RegistryOneShotScanMs=2500, RegistryHookFollowUpScanMs=0, VerboseLogging=false,
 -- Superseded by the separate Bitsbb01PaldiumCrystals original-geometry overlay; production unchanged.
 PaldiumDepositMesh=nil,
 Sites={
  BB01_PaldiumMiningSite={
   Enabled=true,ProductDataRowId="BB01_PaldiumMiningSite",ProductItemId="Pal_crystal_S",
   SourceBuildClass="BP_BuildObject_CopperPit_C",SourceNativeItemId="CopperOre",RequiredWorkAmount=2000.0,
   PaldiumVisual=true
  },
  BB01_PaldiumMiningSiteII={
   Enabled=true,ProductDataRowId="BB01_PaldiumMiningSiteII",ProductItemId="Pal_crystal_S",
   SourceBuildClass="BP_BuildObject_CopperPit_2_C",SourceNativeItemId="CopperOre",RequiredWorkAmount=1000.0,
   PaldiumVisual=true
  }
 }
}
