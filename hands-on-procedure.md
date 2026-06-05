# Hands-on session 

## Today's target

Understand how to use each software. 
Provide an example of environment for starting tasks

## Environment 
at lxplus: ROOT 6.34, LCG 107 
```bash
source /cvmfs/sft.cern.ch/lcg/views/LCG_107/x86_64-el9-gcc14-opt/setup.sh
source /eos/experiment/fasernu-data0/test/ken/2026June_fnupipeline_tutorial/software/fedra2022/Fedra2022/setup_new.sh
```

### Pre-compiled softwares
Prepared in `/eos/experiment/fasernu-data0/test/ken/2026June_fnupipeline_tutorial/software`


### Before starting tasks 
Please prepare work directory in your area on lxplus.
I recommend EOS or afs work directory (/afs/cern.ch/work/<first_character_of_your_user_name>/<your_user_name>/)

```bash
cd /afs/cern.ch/work/<first_character_of_your_user_name>/<your_user_name>/
mkdir -p 2026June_fnupipeline_tutorial/workdir
cd 2026June_fnupipeline_tutorial/workdir/

DIR_SOFT="/eos/experiment/fasernu-data0/test/ken/2026June_fnupipeline_tutorial/software"
DIR_BUILD="$DIR_SOFT/fnupipeline/build/"
DIR_DATA=/eos/experiment/fasernu-data0/test/ken/2026June_fnupipeline_tutorial/bt_files/F222/zone2/
```

### pre-processed data
saved in /eos/experiment/fasernu-data0/test/ken/2026June_fnupipeline_tutorial/preprocessed_results/
This tutorial procedure is simplified one. 
If you want to skip a few commands or check the correct outputs, please check files in this folder. 


## Commands 


### shower alignment 
```bash
mkdir shower_align_results && cd shower_align_results
$DIR_BUILD/ShowerAlignmentExec --target $DIR_DATA/b032.root --reference $DIR_DATA/b031.root --write-cluster --output shower_align_F222_zone2_031_032

# Iterate over plate 31-34
# Add 0 padding so that the files always have 3 digits.
# Run them all in parallel.
for i in {31..34}; do
    j=$((i+1))
    printf -v i_padded "%03d" $i
    printf -v j_padded "%03d" $j
    $DIR_BUILD/ShowerAlignmentExec --target $DIR_DATA/b${j_padded}.root --reference $DIR_DATA/b${i_padded}.root --write-cluster --output shower_align_F222_zone2_${i_padded}_${j_padded} &
done
```

repeat for 5 plates, 31-35

Preprocessed results: 

### Merge parameter
```bash
cd ../
$DIR_BUILD/ComposeAffine -i shower_align_results -o merged_shower_align/ -r 31
```

Preprocessed results: 

### Split bt 
```bash
mkdir -p F222/zone2/bt_split
$DIR_BUILD/SplitBTExec --input-toml merged_shower_align/merged_031_032.toml --target-num 32 --reference-num 31 --input-bt $DIR_DATA/b032.root --output-dir F222/zone2/bt_split/

# Iterate over plate 31-35
# Add 0 padding so that the files always have 3 digits.
# Run them all in parallel.
for i in {31..35}; do
    printf -v i_padded "%03d" $i
    $DIR_BUILD/SplitBTExec --input-toml merged_shower_align/merged_031_${j_padded}.toml --target-num ${j} --reference-num 31 --input-bt $DIR_DATA/b${j_padded}.root --output-dir F222/zone2/bt_split/
done
```
(example, case for plate 32) 
it takes a few minutes on lxplus. 

repeat for plate 31-35 

Preprocessed results: 


### Filter bt 
```bash
mkdir -p F222/zone2/bt_filter/reco032
$DIR_BUILD/FilteringBTExec --input-bt F222/zone2/bt_split/reco032/b032.root --output-dir F222/zone2/bt_filter/reco032 --plate 32 
```

repeat for plate 31-35 

Preprocessed results: 

### Parameter reset
Now shower alignment parameters were applied and new data produced. 
Reset x-y alignment parameters for next process. 
```bash
mkdir reset_shower_align 
$DIR_BUILD/ComposeAffine -i shower_align_results  -o reset_shower_align   --reset  -r 31
```
Preprocessed results: 

### Two plate alignment
```bash
mkdir two_plate_align_results && cd two_plate_align_results
mkdir -p reco032/2plate_align_F222_zone2_031_032 
$DIR_BUILD/AlignmentExec --target ../F222/zone2/bt_filter/reco032/b032.root --reference ../F222/zone2/bt_filter/reco032/b031.root --input ../reset_shower_align/reset_031_032.toml --output reco032/2plate_align_F222_zone2_031_032 --plot reco032/2plate_align_F222_zone2_031_032 --cut "chi2<7.0&&N1<=1&&N2<=1&&sqrt(ax*ax+ay*ay)>0.02"  --log-level debug
```

for plate 34-35
```bash
date && $DIR_BUILD/AlignmentExec --target ../F222/zone2/bt_filter/reco032/b035.root --reference ../F222/zone2/bt_filter/reco032/b034.root --input ../reset_shower_align/reset_034_035.toml --output reco032/2plate_align_F222_zone2_034_035 --plot reco032/2plate_align_F222_zone2_034_035 --cut "chi2<7.0&&N1<=1&&N2<=1&&sqrt(ax*ax+ay*ay)>0.02"  --log-level debug >& log_twoplate_align.txt && date
```
repeat for plate 31-35

Preprocessed results: 

### Merge parameter
```bash
cd ../
mkdir  -p merged_two_plate_align/reco032
$DIR_BUILD/ComposeAffine -i two_plate_align_results/reco032 -o ./merged_two_plate_align/reco032 -r 31
```

Preprocessed results: 

### Tracking 
Now two-plate alignment parameters are ready. Let's start the tracking. 

```bash
mkdir -p pl031_060/reco032
$DIR_BUILD/TrackingExec --num-plates 5 --num-first-plate 31 --input-bt-dir F222/zone2/bt_filter/reco032 --input-toml-dir merged_two_plate_align/reco032 --depth-max 6  --output-dir pl031_060/reco032 --output-lnk linked_tracks.root --cut "chi2<15.0&&N1<=2&&N2<=2"  --log-level debug
```

No prepreocessed results prepared.
Try it!!

### Fine alignment 
```bash
mkdir -p F222/zone2/fine_tracks/pl031_035/
$DIR_BUILD/FineAlignmentExec --backend 0 --proc-function all --num-plates 4 --min-nseg-align 4 --num-first-plate 31 --input-bt-dir F222/zone2/bt_filter/reco032 --input-toml-dir merged_two_plate_align/reco032 --input-lnk pl031_060/reco032/linked_tracks.root --output-dir F222/zone2/fine_tracks/pl031_035/ 
```

### parameter reset 

```bash
mkdir -p reset_merged_two_plate_align/reco032
$DIR_BUILD/ComposeAffine -i merged_two_plate_align/reco032 -o reset_merged_two_plate_align/reco032 --reset --output-prefix "merged" -r 31 

```
### Tracking 
```bash
date && $DIR_BUILD/TrackingExec --num-plates 4 --num-first-plate 31 --input-bt-dir F222/zone2/fine_tracks/pl031_035/bt_finealign/ --input-toml-dir reset_merged_two_plate_align/reco032 --depth-max 6  --output-dir F222/zone2/fine_tracks/pl031_035/reco032 --output-lnk linked_tracks.root --cut "chi2<15.0&&N1<=2&&N2<=2"  --log-level debug >& log_tracking.txt && date 
```

### Format conversion
All linked_tracks.root is the format in the FnuPipeline. If you have usual format with FEDRA, you have to convert it. 
```bash
$DIR_SOFT/fnureconnection/build/ -i F222/zone2/fine_tracks/pl031_035/reco032/linked_tracks.root  -o F222/zone2/fine_tracks/pl031_035/reco032/linked_tracks_fedra.root  
```

### Sample scripts 

Sample scripts used during validation. 
/eos/experiment/fasernu-data0/test/ken/2026June_fnupipeline_tutorial/sample_script
You may need to edit paths in the scripts (all paths are written for a chiba server) 

Process in the following order.
ExecShoweralign_Parallel.sh

ExecMergeShowerAffine.sh

ExecSplitBT_Parallel.sh

ExecFilteringBT_Parallel_all.sh

ExecResetShowerAffine.sh

ExecTwoPlatealign_Parallel_reco32.sh

ExecTwoPlatealign_Parallel_all.sh

ExecMergeTwoPlateAffine.sh

ExecTracking_Parallel_all.sh

ExecCompactToFedra_Parallel_all.sh

ExecDataQualityCheck_Parallel_all.sh

ExecFineAlign_Parallel_all.sh

ExecResetTwoPlateAffine.sh

ExecTrackingFineAlign_Parallel_all.sh

ExecCompactToFedraFineAlign_Parallel_all.sh

ExecDataQualityCheckFineAlign_Parallel_all.sh